# Final style and accuracy regression gate (Step 6E, final pass after the second micro-fix)

**Verdict: one sentence needs a scope repair.** The second micro-fix resolved R1 cleanly and introduced nothing new. A fresh read against the pre-6D text found one regression that Step 6D's trimming introduced and that both earlier gate passes missed: a sentence in §4.1 now states a result for all models that holds only for the pooled model, Study 4 and Study 6. Three single studies kept null support under the same test, so the sentence drops counter-evidence and contradicts Supplement Table S13. Nothing else blocks publication.

This file replaces the second gate report (commit `c44e7b3`, `GATE: MICRO-FIX (1 item)`).

Reviewed: `manuscript/rendered/manuscript_with_supplement.pdf` (48 pages: main 1–11, supplement S1–S37), `results/prose_audit.json`, `results/verdicts.json`, `review/editorial/round1_review.md`, `review/editorial/round2_editorial.md` and `rubrics/style_and_editorial.md`. The three PDFs match the hashes in `results/render_receipt.json`, and the merged PDF's text equals the main and supplement PDFs joined. The main article was read in full. Its numbers were traced to `results/verdicts.json`, `results/concordance.json`, `results/tier2/T2-02.json` and the supplement tables. No manuscript or analysis file was edited.

## 1. Item for the micro-fix

### R2 · §4.1, paragraph 3, sentence 6 (p. 6, lines 1–2) · Stress-prior result stated without its scope

- Quote: "Tighter stress priors (SD 0.25) and a directional all-positive prior (SD 0.524) did not reach moderate support for either hypothesis (Supplement Section C)."
- Problem: the sentence follows one that names Study 6, Study 2, Study 3 and Study 5, and it carries no scope of its own, so it reads as covering every threat model. Supplement Table S13 (p. S28) shows it holds for three of the six:

  | Model | Stress prior (SD 0.25), BF₀₁ | All-positive prior (SD 0.524), BF₁₀ | Sentence holds |
  |---|---|---|---|
  | Pooled | 0.75 | 1.52 | Yes |
  | Study 4 | 0.45 | 2.97 | Yes |
  | Study 6 | 1.58 | 1.08 | Yes |
  | Study 2 | 5.56 | 0.03 | No: moderate null support under the stress prior |
  | Study 3 | 11.33 | 0.07 | No: strong null support |
  | Study 5 | 11.57 | 0.02 | No: strong null support |

  In Studies 2, 3 and 5 the all-positive Bayes factors also favour the null strongly (their reciprocals run from about 14 to 50).
- Origin: Step 6D (commit `a9d2d7f`, finding S06). The pre-6D text limited the claim to "in Study 4" and "pooled" and gave those four values. The compression into one sentence removed the limit. The sentence has been unchanged since, so neither micro-fix caused it.
- Why it matters: a reader concludes that a tighter prior removes null support everywhere. That overstates the case against Ballinger and Crocker's no-threat conclusion and omits sensitivity evidence in their favour.
- Fix: restore the scope and keep the counter-evidence in one clause. For example: "In the pooled model, Study 4 and Study 6, tighter stress priors (SD 0.25) and a directional all-positive prior (SD 0.524) did not reach moderate support for either hypothesis, whereas Studies 2, 3 and 5 kept at least moderate null support under both (Supplement Section C)." This adds no empirical digits.

## 2. R1 from the second gate is resolved

§3, paragraph 1, last sentence (p. 3) now reads: "Combining those 4 targets with the 36 direct failures gives 40 values that failed convergence in the authors' pooled models for coworker race, need to belong, and minority valuing, and in the Bayes factor only for political-ideology moderation (Supplement Sections B and D)."

This matches the saved output. The 36 direct failures are 16 coworker-race, 16 need-to-belong and 4 minority-valuing values (`results/concordance.json`). The 4 Bayes factors that still fail after label harmonisation are those for coworker race, need to belong, minority valuing and political ideology (`results/tier2/T2-02.json`). The sentence also agrees with §4.2 (p. 7) and with Supplement Sections B and D (pp. S13, S31–S32). It is the only change to the manuscript source since the second gate.

## 3. What else was checked and holds

**Regressions from Step 6D.** Apart from R2, no broken syntax, no point estimate confused with an interval bound, no new overclaim and no absence wording. I listed the 42 numbers that Step 6D removed from the main text and checked each summary sentence that replaced them. The others remain accurate: for example, "The other three indicators strongly favoured the null (BF₀₁ = 14.89 to 20.10)" matches Supplement Section C (p. S24) and "No order difference excluded zero" matches Supplement Table S15.

**Abstract, tables and body agree.** Belonging (0.20 [0.09, 0.30]), bias expectations (0.17 [0.06, 0.27]), the 0.179 SD margin, Study 4 identity concerns (0.34 [0.15, 0.54], BF₁₀ = 34.19), political ideology (BF₀₁ = 3,987 to 2.26) and group valuing (0.74 [0.63, 0.84]) are identical in the abstract, §4, Table 2 and Figure 1, and match `results/verdicts.json`. The reproduction counts add up (233 + 36 = 269; 269 + 3 + 5 + 65 = 342; 29 + 36 = 65; 269 + 24 = 293). The eleven pooled moderation comparisons in §4.2 split three passing and eight failing, as in Supplement Table S11. The abstract is 243 words.

**Content that had to survive trimming.** Present and intact: every key finding with its estimate and uncertainty; the sensitivity results that favour the original conclusions (joint null Bayes factor rising to 247.92 under random slopes, null support above 10 in Studies 2, 3, 5 and 6 under the 0.524 prior, ideology invariance at BF₀₁ = 307.81 under that prior, retained null support in Study 6p and Study 5 for all-inclusive wording), with the one exception in R2; the three author-code errors, the two harmless reporting mismatches and the statement on third-party software; the AI authorship statement with its pointer to the model-by-role CRediT table in Supplement Section F; and the Social Impact section covering both the original claims and this reproduction.

**Jargon and category words.** No formal verdict category appears as a prose word in the main text ("cluster-robust" is a method name), no internal claim, check or choice ID appears, and none of the pipeline vocabulary flagged in round 2 has returned. Spelling is British apart from the proper name "National Opinion Research Center" and reference titles.

**Visual sanity.** All 48 pages were rasterised. I inspected the 11 main pages and 33 of the 37 supplement pages (all 29 portrait pages and four of the eight landscape pages of Table S10); the supplement text is identical to the render inspected page by page at the first gate. No text box lies within 10 pt of a page edge and no ink touches an edge on any page. Table 1, Table 2 and both figures are legible, with titles above and notes below. No prime character ("′") in any PDF, no unresolved citation or cross-reference, and the only placeholders are the intended human sign-off fields.

## 4. Optional, not counted

1. §4, opening paragraph (p. 4): "(87.53 on unrescaled rerun)" is the registered check's high-precision reference refit (Supplement Table S11). Supplement Table S10 lists the script rerun of the same Bayes factor as 80.081, so "87.53 in the registered reference refit" would stop a reader from thinking the two disagree.
2. §4.5, paragraph 2 (p. 8): "from 2008 to 2014 (−0.11 to −0.07 SD ...)" reads as a range but gives the 2008 and 2014 means; the 2012 mean in Figure 2 is higher (about −0.02).
3. Table S21 (pp. S34–S35): the rows for this gate and the cold replay still read "Assigned (post-polish verification)" and should be updated when those steps complete.

GATE: MICRO-FIX (1 item)
