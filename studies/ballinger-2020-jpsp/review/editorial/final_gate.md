# Final style and accuracy regression gate (Step 6E, recheck after the micro-fix)

**Verdict: one sentence still needs a one-clause repair.** The micro-fix resolved all six items from the first gate (G1–G6) without garbling anything, but the sentence rewritten for G5 now attributes all 40 non-converged values to three model families when one of them belongs to a fourth, political ideology. Nothing else blocks publication.

This file replaces the first gate report (commit `9b357f8`, `GATE: MICRO-FIX (6 items)`).

Reviewed: `manuscript/rendered/manuscript_with_supplement.pdf` (48 pages: main 1–11, supplement S1–S37), `results/prose_audit.json`, `results/verdicts.json`, `review/editorial/round1_review.md`, `review/editorial/round2_editorial.md`, `review/editorial/round2_disposition.md` and `rubrics/style_and_editorial.md`. The three PDFs match the hashes in `results/render_receipt.json`. The main article was read in full and all 11 pages inspected at reading size. Since the first gate, the rendered main text differs only in the eight passages edited for G1–G6, and the supplement PDF differs only in its timestamp metadata, so the first gate's page-by-page checks of the supplement carry over; all 48 pages of the merged PDF were rasterised again to confirm the merge. No manuscript or analysis file was edited.

## 1. Item for the micro-fix

### R1 · §3, paragraph 1, last sentence (p. 3) · One of the 40 non-converged values is assigned to the wrong models

- Quote: "Combining those 4 targets with the 36 direct failures gives 40 values where the authors' pooled models for coworker race, need to belong, and minority valuing failed convergence (Supplement Sections B and D)."
- Problem: the 36 direct failures do all sit in those three model families (16 coworker-race, 16 need-to-belong and 4 minority-valuing values in `results/concordance.json`). The 4 Bayes factors that still fail after the label is harmonised are `t10_cow_bf01`, `t10_ntb_bf01`, `t9_mval_bf01` and `t10_pol_bf01` (`results/tier2/T2-02.json`, "harmonised: Not reproducible", "convergence diagnostics failed"). The fourth is the pooled political-ideology moderation Bayes factor: its rerun null model had one divergent transition (rerun 1,771.71 against the printed 1,872.98), while the political-ideology coefficients reproduced within tolerance. So 39 of the 40 values fit the sentence and one does not. The sentence also sits uneasily with §4.2 (p. 7), which lists "the unrescaled-to-rescaled comparison for political ideology" among the convergence failures, and with Supplement Table S10. Before the micro-fix the sentence said that the 40 targets "showed that several of the authors' own pooled Bayesian models" for the three families failed, which did not claim that all 40 belonged to them; the rewrite for G5 made the list exhaustive.
- Fix: add political ideology to the sentence, limited to its Bayes factor. For example: "... gives 40 values that failed convergence checks in the authors' pooled models for coworker race, need to belong and minority valuing and, for its Bayes factor only, political-ideology moderation." This wording adds no hand-typed count.

## 2. The six items from the first gate are resolved

| Item | Location | Now reads | Check |
|---|---|---|---|
| G1 | §2, paragraph 5 (p. 2) | "For their pooled sample (*n* = 1,417), Ballinger and Crocker (2021) simulated the widest region around zero their design could exclude with 80% power" | Matches p. 75 of the accepted manuscript ("(n = 1,417) ... maximum ROPE of [-.179, .179] 80% of the time"). The unsupported timing claim is gone. |
| G2 | §3, paragraph 4 (p. 4) | "Rather than executing every script linearly end to end, our runner evaluated focal analyses in source order, kept the scripts' own seeds, and continued past isolated non-focal errors that affected no focal value" | Matches Supplement Section B (p. S12). |
| G3 | §4.1, paragraph 2 (p. 5); Table 2 note (p. 6) | "(printed BF₀₁ = 79.27; rescaled 104.31)"; the note now separates values marked "printed" from "joint" values | Both labels agree with the §4 opening paragraph and Table 2 rows 1–3. |
| G4 | §2, paragraph 4 (p. 2); AI Authorship statement (p. 10) | "That audit found that one verification session had read the original Study 1 script, so its six findings were excluded from planning" | Matches Supplement Section E (p. S32). The statement now says "operating under a paper-only remit". |
| G5 | §3, paragraph 1 (p. 3) | "29 flags involved a generic label mismatch ... 24 met tolerance (diagnostic agreement 293 of 342), 1 became a minor deviation, and 4 still failed convergence checks" | The counts now add up (29 + 36 = 65; 269 + 24 = 293; 36 + 4 = 40). R1 concerns the sentence that follows. |
| G6 | Abstract, sentences 1–2 (p. 1) | "Ballinger and Crocker (2021) analysed ... Their abstract concluded that" | Attribution sits on the right verb. The abstract is 244 words. |

## 3. What else was checked and holds

**No new regression in the edited passages.** No broken syntax, no point estimate confused with an interval bound, no new overclaim or absence wording. The two numbers the micro-fix introduced (1,417 and 79.27) resolve in `intake/original_values.yaml`. The pooled sample in §2 (*n* = 1,417, the authors' Table 9 count) differs from the 1,354 in §4.1 because the registered models use complete cases on all four indicators in six studies; Supplement Table S7 gives both.

**Abstract, tables and body agree.** Belonging (0.20 [0.09, 0.30]), bias expectations (0.17 [0.06, 0.27]), the 0.179 SD margin, Study 4 identity concerns (0.34 [0.15, 0.54], BF₁₀ = 34.19), political ideology (BF₀₁ = 3,987 to 2.26) and group valuing (0.74 [0.63, 0.84]) are identical in the abstract, §4, Table 2 and Figure 1.

**Content that had to survive trimming is intact.** The first gate's checks stand, because the text outside the eight edited passages is unchanged: every key finding with its estimate and uncertainty; the sensitivity results that cut the other way (the joint null Bayes factor rising to 247.92 under random slopes, null support above 10 in Studies 2, 3, 5 and 6 under the narrower prior, ideology invariance at BF₀₁ = 307.81 under that prior, retained null support in Study 6p and Study 5); the three author-code errors, the two harmless reporting mismatches and the statement on third-party software; the AI authorship statement with its pointer to the model-by-role CRediT table in Supplement Section F; and the Social Impact section covering both the original claims and this reproduction.

**Jargon and category words.** No formal verdict category is used as a prose word in the main text ("cluster-robust" is the only hit, as a method name), no internal claim or check ID appears, and none of the pipeline vocabulary flagged in round 2 has returned. Spelling is British apart from the proper name "National Opinion Research Center".

**Visual sanity.** No clipped, overlapping or illegible exhibit on any of the 48 pages. Table 1, Table 2 and both figures are legible, with titles above and notes below. The Table S10 landscape pages are clean. No prime character ("′") in any of the three PDFs, no unresolved citation or cross-reference, and the only placeholders are the intended human sign-off fields.

## 4. Optional, not counted

These three were listed in the first gate and are unchanged.

1. Table S21 (pp. S34–S35): the rows for this gate and the cold replay still read "Assigned (post-polish verification)" and should be updated when those steps complete, so the table is true at release.
2. §5, last sentence (p. 9): "verifying national trends with full GSS design weights and Hispanic-origin codes, requires new empirical data" merges two needs. Only the workplace question needs new data; the survey check needs the fuller public GSS file.
3. §5, paragraph 1 (p. 8): Stevens et al. (2008) is cited among "earlier evidence that multicultural framing elicits threat", although the Introduction presents it as theoretical work.

GATE: MICRO-FIX (1 item)
