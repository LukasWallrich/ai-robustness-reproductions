# Final regression gate (Step 6F)

**Outcome.** One blocking item: the last sentence of the rewritten Abstract attaches the manager vignette's design limits to causal mediation (M1). Everything else passes. All eighteen Protected Distinctions are intact at their canonical homes, no number, label or exhibit regressed between the post-6C commit (`891d4b0`) and the post-6E commit (`ebcac19`), and the changed pages of the rendered PDFs are visually clean.

Page numbers refer to `manuscript/rendered/manuscript_with_supplement.pdf` (main text pp. 1–13, supplement pp. S1–S19). `#k` refers to the Protected Distinctions in `review/editorial/round1_disposition.md`, read with the two corrections recorded under S19 in `round2_disposition.md` (46 outcome-blind findings; disadvantaged control-slope interval [−0.25, 0.01]).

## 1. Abstract: what one reading gives

The abstract changed, so I read `review/editorial/abstract.txt` before any edit log.

**Main finding, in my words.** Workers in five online experiments were told either that a neutral manager would give the bonus to the top performer, or that a biased manager favoured one colour group and could override performance. Both groups under the biased manager put in less effort than the neutral group, and the disfavoured group put in less than the favoured group. An R translation of the authors' Stata script and workbook recovered these directions, and the three pooled effort differences survived preregistered alternative analyses.

**Its limit, in my words.** The comparison with the neutral manager changes two things at once (favouritism, and loss of a guaranteed performance rule), so only the disfavoured-versus-favoured difference (−0.27 SD, 95% CI [−0.49, −0.06]) isolates being disfavoured. The belief pathway is an association on a measured, unmanipulated variable that a modest hypothetical confounder could account for. The claim that the effort gap feeds back into managers' judgements cannot be tested.

**Against §1.2 of `rubrics/style_and_editorial.md`.** The abstract opens with the question, says who was compared and what the authors found, states translation and partial manager coverage plainly, carries one magnitude with its unit and reference group, and ends on the inference and its limit. At 208 rendered words it is inside the 160–210 target. I could state the finding and the first two limits without the body. I could not state from the abstract alone *why* the feedback claim is untestable, because the final sentence does not say which study lacks a comparison arm (M1).

## 2. Blocking item

### M1 · `manuscript/manuscript.qmd` line 21 — Abstract, final sentence (p. 1)

- **Quote.** "Without a comparison arm or follow-up decisions, neither causal mediation nor a self-fulfilling prophecy is testable here."
- **Regression.** The post-6C abstract tied these two limits to their study: "the vignette lacked a control arm or follow-up decisions". The 6E rewrite dropped the subject, so the missing comparison arm and follow-up decisions now govern both nouns.
- **Why it is wrong.** Causal mediation concerns the worker experiments, which had a comparison arm. Its limit is the one the preceding sentence already gives (beliefs observed, not manipulated; hypothetical confounding), as §4.2 states. The missing comparison arm and follow-up decisions are Study 6 limits (§2.3: "the decisive design threats in Study 6 (missing comparison arms, … unobserved follow-up decisions)"; §4.4). Coming two sentences after "neutral comparisons mix favouritism with losing a guaranteed bonus", "a comparison arm" can also be read as the missing neutral-discretionary arm of #16, which is a limit on the control contrasts and not on either claim named here. `round2_disposition.md` §1 describes the intended reading ("no comparison arm or follow-up decisions in the separate 12%-gap manager vignette"); the text does not say it.
- **Fix goal.** Give each untestable claim its own reason: causal mediation because beliefs were measured rather than manipulated, the self-fulfilling prophecy because the manager vignette had no comparison arm or follow-up decisions. One illustrative wording, which adds three words: "…and a modest hypothetical confounder could remove a causal effect, leaving causal mediation untestable. Lacking a comparison arm or follow-up decisions, the manager vignette cannot test a self-fulfilling prophecy."
- **Guardrails.** #1(b): the vignette stays a separate study of participants with management experience. #2: the negative indirect associations survived and the confounder stays hypothetical. Keep the abstract near 210 rendered words and leave every other sentence, including the two inline-bound values, untouched. The edit touches no inline R code; re-render all six outputs and re-extract `abstract.txt` afterwards.

## 3. Protected Distinctions after 6E

Each entry was checked in the rendered text at its canonical home, not only in the audit table of `round2_disposition.md`.

| `#k` | Home | Status | Evidence in the revised text |
|---|---|---|---|
| #1 | Abstract, §5 | Intact; see M1 for the adjacent sentence | (a) "Comparing disfavoured against favoured workers holds discretion constant and still shows lower effort"; §5 para 2 matches. (b) "Separately, participants with management experience told one group worked 12% harder than the other". (c) "excluded workers". The single magnitude matches Table 2 (−0.27 [−0.49, −0.06]) |
| #2 | Abstract, §4.2, §5 | Intact | Associations "survived"/"persisted"; ρ* = 0.16 called a "modest hypothetical residual correlation" under a linear single-mediator model in all three homes |
| #3 | §2.1 | Intact | Promised rules against actual full-bonus payment (pp. 1896–1897); Study 6 sample, randomised colour, 1–7 items (six, six, three), −3 to +3 recoding matching the release |
| #4 | §2.3, Statements, Supplement E | Intact | §2.3: paper-only remit, partial run, both breaches, quarantine, "no call ever reached raw worker outcomes". Counts (682, 46, 11, ten plus one) and stage IDs are in Supplement E, p. S15 |
| #5 | §2.3, Table 3 | Intact | "No robustness check was registered or run for Study 6"; four means 1.08–1.69 kept apart from warmth 0.43 [0.26, 0.59]; Table 3 title and note repeat "no registered robustness check" |
| #6 | §2.3, Supplement C | Intact | "Three verification layers stay strictly separate"; tolerances and draw cutoffs (4,950/5,000; 19,800/20,000; none for `T1-06`) are in Supplement C, p. S10 |
| #7 | §3 | Intact | Torka et al. (2026) Tables 6–7 credited; centred means 1.08–1.69 against uncentred 5.42 and 5.69 in Supplementary Table 25 |
| #8 | §3 | Intact | 1,184 / 102 and 1,042 / 101 and 1,041; "the Figure 2 caption convention stays unresolved" |
| #9 | §3, Supplement B | Intact | Four categories kept apart in plain words, plus "No third-party package defect"; commands and line numbers 232, 241, 233, 242, 303, 304 remain in Supplement B |
| #10 | Supplement D, §3 | Intact | Partition 6 + 2 + 5 + 40 = 53 across `K18`, `K8`, `K22` and the mediation and effort classes, separate from print discrepancies; §3 summary now names all four blocks |
| #11 | §4.1, Figure 2 | Intact | (a) benchmark met, intervals exclude zero, "do not rule out effects less than half as large", bound −0.01; (b) 51.2%, 49.9%, 49.9%, also printed in Figure 2; (c) −0.33 against −0.30; (d) credits on pp. 1893, 1896 and Torka Table 10; (e) Fisher *p* = .124 with the caveat; (f) Supplementary Table 20 rationale unverified without dismissing other grounds |
| #12 | §4.2, Figure 1 note | Intact | (a) mixed outcome; (b) both TNIEs more negative and excluding zero, PNIE [−0.19, 0.01] and [−0.25, 0.01]; (c) *F*(2, 933) = 1.03, *p* = .357 on all 939; (d) endpoint reduction, clustering and incomplete profiles kept apart (32.5 above 25); (e) +0.4 pp [−2.0, 2.9]; (f) 0.0011 |
| #13 | §4.2, §5 | Intact | (a) direct −0.21 and indirect −0.05 [−0.08, −0.02]; (b) −33.5 pp [−234.3, −0.2], 0.42% against 2.5%; (c) both Fieller intervals overlap 50%; (d) stress never measured |
| #14 | §4.3, §5 | Intact | (a) "for Studies 4 and 5 only", pooled *n* = 844; (b) *r* = .91 and SI §4; (c) widths about 0.33 SD, "slightly smaller point estimates", raw-attempt intervals already spanning zero; (d) accuracy caveat and Study 3 |
| #15 | §4.4, Table 3 | Intact | 119 recruited, 107 analysed, deposit of 107 aligned records, printed-precision reproduction including "promote or award a bonus", three untestable design limits |
| #16 | §5 | Intact | "Without a category-neutral discretionary arm, the data cannot test…", against the gap that "holds discretion constant" |
| #17 | §5.1, §3, Supplement D | Intact | Eight planned checks; "one retrospective diagnostic" covers both Study 4 anomalies; Table S16 note says no ticket alters a rating |
| #18 | Tables 2–3, Supplement B–D | Intact | Table 2: pooled and pairwise *n* (701, 696, 685), mapped *d* with no *p* against observed *A*, untransformed attempts comparator, † on `T1-05`, `T1-06`, `T1-08`, *z* against *t*(935). Study 6 direction key moved with its rows to the Table 3 note. Table S9 keeps `Trans. vs. recode`; Table S12 keeps four samples; `T2-02` percentage-excess definition present |

No distinction was inverted or blurred, and none was pushed back into the Abstract or Methods: the abstract carries one effect size, and §2.3 no longer carries tolerances or audit counts.

## 4. Diff regressions and mechanical breaks

- **Numbers.** Every numeric token in the post-6E supplement also appears in the post-6C supplement. In the main text the only new tokens are the six interval limits for the three single-item rows of Table 3 (which match the printed and translated values in Table S9) and reformatted *p* values (.124, .036). Tokens that left the main text (tool-call and finding counts, tolerances, script line numbers, study-level accuracy percentages, two study-level *d* values and one Studies 3–5 pooled *d*) remain in Supplement B–E, Tables S14–S15 or Figure 2.
- **Table 2 after its rebuild.** All 19 rows (38 estimate cells) are identical to the post-6C table, and the Right-column values match `results/tier1/T1-01.json`–`T1-08.json`. The three Study 6 rows moved unchanged to Table 3. The mediation rows were reordered so disadvantaged precedes advantaged; labels and values moved together (`T1-02`: −0.21 disadvantaged, −0.19 advantaged; `T1-05`: −0.22 and −0.19; `T1-06`: −0.19 and −0.14).
- **Abstract against tables and body.** Apart from M1, no contradiction. The abstract's −0.27 [−0.49, −0.06] is the Knapp–Hartung row of Table 2; "107 retained managers" and "twelve excluded" match §2.2 and §4.4.
- **6D HARD fixes, checked in the text.** S01: plain design description, one magnitude on the within-discretion comparison, one set of labels, check names and the unscoped correct-search clause gone (the remaining defect is M1). S02: §2.3 keeps the three decision-relevant statements and the yardstick. S03: §2.2 retitled; the three freshly standardised checks explained in words. S04: both indirect-effect definitions explained and weighed together. S05: Table 2 landscape with one quantity per column; Study 6 in its own Table 3. S06: §4.3 heading and §5 agree with the body on registration scope.
- **Syntax and exhibits.** No leaked inline code, unresolved citation or cross-reference, or stray markup in the PDF text; the only bracketed placeholders are the five required human sign-off fields. Tables 1–3, Figures 1–2 and Tables S1–S22 are numbered and titled. `manuscript/figures/` holds one file, which is referenced.
- **Audits.** `results/prose_audit.json` passes with no hard or soft findings (4,585 source main words, 208 rendered abstract words, no uncaptioned supplement table). `results/verdicts.json` is unchanged since Step 4B: C1–C3 Qualified and C4 Untested, matching Table S4, and no formal rating word is used as a rating in the main prose. `results/render_receipt.json` hashes match all six rendered files, with 1,009 numeric tokens in both HTML and DOCX.

## 5. Visual sanity of changed pages

All 13 main-text pages and 16 of 19 supplement pages changed; pp. S6, S7 and S11 did not. The separate `manuscript.pdf` and `supplement.pdf` are page-for-page identical in text to the combined file, so the combined file was rasterised.

- Nothing is clipped, overprinted or broken across a page on any changed page.
- Table 1 (p. 4) and Table 3 (p. 10) sit whole with their notes. Table 2 (p. 8) fits one landscape page with one line per row. The white space at the foot of pp. 3 and 5 comes from keeping Table 1 and Figure 1 unbroken.
- Figure 2 (p. 7) at its reduced height shows all weights and intervals without overlap. Figure 1 (p. 6) legend labels match its note.
- Table S9 (pp. S8–S9) in compact portrait is dense but legible, with no colliding columns and its note attached. Tables S12–S15 (pp. S12–S13) and S16–S21 are clean. ρ* and the Supplement C formulas render as mathematics.

## 6. Non-blocking suggestions

1. §2.3 now says "Two primary checks" and Figure 1 says "registered primary alternatives", while Table 1 still labels the same two checks "Core" and its note says "Core checks govern…". "Primary" is also used two sentences later for the verification layer ("primary model-verification requirements"). One term for `T1-01` and `T1-02` across text, table and figure would help.
2. Abstract: "a modest hypothetical confounder could remove a causal effect" is looser than §4.2 ("would eliminate both causal indirect effects"). If the sentence is reopened for M1, "could account for the association" is closer to what the sensitivity analysis shows.
3. Figure 1 note: "distinct from the translated KHB helper in Supplement Section C" reads as though the helper lives in Section C; Supplement A places it in Section B, and Section C explains the difference.

## 7. Record

- **Inspected.** `git diff 891d4b0 ebcac19` for `manuscript/manuscript.qmd` and `manuscript/supplement.qmd`; post-6C and post-6E text snapshots (`3a17f91`, `560163b`); `review/editorial/round2_editorial.md`, `round2_disposition.md`, `round1_disposition.md`; `results/prose_audit.json`, `results/verdicts.json`, `results/render_receipt.json`, `results/tier1/T1-01.json`–`T1-08.json`; the three rendered PDFs.
- **Rasters.** Changed pages were rasterised to a temporary directory under `/tmp` and the PNGs removed.
- **Not changed.** No manuscript, supplement, analysis or results file.

GATE: MICRO-FIX (1 items)
