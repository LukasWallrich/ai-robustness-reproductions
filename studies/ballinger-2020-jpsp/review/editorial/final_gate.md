# Final style and accuracy regression gate (Step 6E, confirmation pass after the third micro-fix)

**Verdict: nothing blocks publication.** The third micro-fix resolved R2 correctly and introduced nothing new. A fresh read of the final render found no garbled sentence, no swapped number or label, no new overclaim and no contradiction between the abstract, the tables and the body. Three optional suggestions are listed at the end; none is counted.

This file replaces the third gate report (commit `8bd8ddd`, `GATE: MICRO-FIX (1 item)`).

Reviewed: `manuscript/rendered/manuscript_with_supplement.pdf` (48 pages: main 1–11, supplement S1–S37), `results/prose_audit.json`, `results/verdicts.json`, `review/editorial/round1_review.md`, `review/editorial/round2_editorial.md` and `rubrics/style_and_editorial.md`. The three PDFs match the hashes in `results/render_receipt.json`, and the merged PDF's text equals the main and supplement PDFs joined. The main article was read in full, and its numbers were traced to `results/tier1/T1-02.json`, `T1-04.json`, `T1-05.json`, `T1-06.json` and the supplement tables. No manuscript or analysis file was edited.

## 1. R2 from the third gate is resolved

§4.1, paragraph 3 (p. 6, lines 1–3) now reads: "In the pooled model, Study 4, and Study 6, neither a tighter stress prior of SD 0.25 nor a directional all-positive prior of SD 0.524 reached moderate support for either hypothesis. Study 2, Study 3, and Study 5 kept at least moderate null support under both priors (Supplement Section C)."

Both sentences match Supplement Table S13 (p. S28):

| Model | Stress prior (SD 0.25), BF₀₁ | All-positive prior (SD 0.524), BF₁₀ | Reading |
|---|---|---|---|
| Pooled | 0.75 | 1.52 | Below moderate in both directions |
| Study 4 | 0.45 | 2.97 | Below moderate in both directions |
| Study 6 | 1.58 | 1.08 | Below moderate in both directions |
| Study 2 | 5.56 | 0.03 | Moderate null support; strong under the all-positive prior |
| Study 3 | 11.33 | 0.07 | Strong null support under both |
| Study 5 | 11.57 | 0.02 | Strong null support under both |

The scope is restored and the evidence favouring Ballinger and Crocker's no-threat conclusion in Studies 2, 3 and 5 is stated. This is the only change to the manuscript source since the third gate (commit `628d299`); the supplement source and `setup.R` are unchanged.

## 2. What was checked and holds

**Regressions from Step 6D.** No broken syntax, no point estimate confused with an interval bound, no new overclaim and no absence wording. The sentences that state where an estimate sits relative to a margin are correct against saved output: reduced belonging (0.197 [0.092, 0.302]) exceeds 0.179 SD at its point estimate while its interval spans it; bias expectations (0.168 [0.062, 0.275]) sit below it with an interval that spans it; Study 4 identity concerns (0.343 [0.147, 0.540]) sit above the 0.161 SD margin with a lower bound just below it. Under random slopes, belonging is 0.195 [0.062, 0.326] and lower performance expectations are 0.065 [−0.072, 0.201], as the text says.

**Abstract, tables and body agree.** Belonging (0.20 [0.09, 0.30]), bias expectations (0.17 [0.06, 0.27]), the 0.179 SD margin, Study 4 identity concerns (0.34 [0.15, 0.54], BF₁₀ = 34.19), political ideology (BF₀₁ = 3,987 to 2.26) and group valuing (0.74 [0.63, 0.84]) are identical in the abstract, §4, Table 2 and Figure 1. The reproduction counts add up (233 + 36 = 269; 269 + 3 + 5 + 65 = 342; 24 + 1 + 4 = 29; 4 + 36 = 40; 269 + 24 = 293). The eleven pooled moderation comparisons split three passing and eight failing, as in Supplement Table S11. The rendered abstract is 243 words.

**Content that had to survive trimming.** All present and intact:

- Every key finding with its estimate and interval.
- The sensitivity results that favour the original conclusions: the joint null Bayes factor rising to 247.92 under random slopes; null support well above 10 in Studies 2, 3 and 5 and just above 10 in Study 6 under the 0.524 prior; the stress-prior results restored in R2; ideology invariance at BF₀₁ = 307.81 under the 0.524 prior; null support retained in Study 6p (29.42) and Study 5 (55.54) for all-inclusive wording; colourblind-versus-multicultural null support preserved after documented exclusions in Studies 5 and 6.
- The code-correctness assessment: three author-code errors, two harmless reporting mismatches, zero third-party software bugs, and path edits as the only change needed to run the scripts.
- The AI authorship statement with its pointer to the model-by-role CRediT table in Supplement Section F, and the plain introduction of the AI agent team in §2.
- The Social Impact section covering both the original claims and the risks of this AI-authored reproduction.

**Jargon and category words.** No formal verdict category appears as a prose word in the main text ("cluster-robust" is a method name). No internal claim, check or choice identifier appears in main prose, headings, tables or figure notes. None of the pipeline vocabulary flagged in round 2 has returned. Spelling is British apart from the proper name "National Opinion Research Center" and reference titles.

**Visual sanity.** All 48 pages were rasterised and inspected. The smallest ink margin on any page is about 7.6 mm (the page number on the landscape pages); body content and exhibits sit at least 11 mm from every edge. Table 1, Table 2, Figure 1 and Figure 2 are legible, with bold labels and italic titles above and notes below. The eight landscape pages of Table S10 and all other supplement tables are unclipped with no overprinting. No prime character ("′") occurs in any PDF, no citation or cross-reference is unresolved, and the only placeholders are the intended human sign-off fields.

## 3. Optional, not counted

1. §4, opening paragraph (p. 4): "(87.53 on unrescaled rerun)" is the registered check's high-precision reference refit (Supplement Table S11). Supplement Table S10 lists the script rerun of the same Bayes factor as 80.081, so "87.53 in the registered reference refit" would stop a reader from thinking the two disagree.
2. §4.5, paragraph 2 (p. 8): "from 2008 to 2014 (−0.11 to −0.07 SD ...)" reads as a range but gives the 2008 and 2014 means; the 2012 mean in Figure 2 is higher (about −0.02).
3. Supplement tidy-ups: Table S21 (pp. S34–S35) still lists this gate and the cold replay as "Assigned (post-polish verification)" and should be updated when those steps complete; Table S3, row C4 (p. S4) ends with a double full stop ("selection screens.."), which comes from the frozen text in `results/verdicts.json`.

GATE: PASS
