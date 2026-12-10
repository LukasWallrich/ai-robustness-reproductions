# Final style and accuracy regression gate (Step 6E)

**Verdict: one targeted micro-fix is needed.** Six short passages rewritten in Step 6D now say something the sources do not support, or have lost a qualification that the accuracy round (6A/6B) put in. Each is a one-sentence repair; none needs new analysis, changes a number from saved output, or touches a registered rating. Everything else passes.

Reviewed: `manuscript/rendered/manuscript_with_supplement.pdf` (48 pages: main 1–11, supplement S1–S37; all 48 rasterised and inspected, text extracted and read in full except the row bodies of Table S10, which were sampled and inspected visually), `results/prose_audit.json`, `results/verdicts.json`, `review/editorial/round1_review.md`, `review/editorial/round2_editorial.md`, `review/editorial/round2_disposition.md` and `rubrics/style_and_editorial.md`. The rendered PDFs match the hashes in `results/render_receipt.json`. Passages changed in 6D were compared with the post-6B source (`981723c`), and claims about the original article with `intake/paper.pdf` and `intake/supplement.pdf`. No manuscript or analysis file was edited.

## 1. Items for the micro-fix

Page numbers refer to the main article in the merged PDF.

### G1 · §2, paragraph 5 (p. 2) · Unsupported claim about when the authors derived their margin

- Quote: "Before opening their data, Ballinger and Crocker (2021) simulated the widest region around zero their pooled sample could exclude with 80% power if a multicultural policy increased threat."
- Problem: the accepted manuscript gives no timing. Its p. 75 computes the bound from the realised pooled sample ("Comparing the multicultural versus colorblind conditions (*n* = 1,417), our 95% HDI could fall beyond a maximum ROPE of [-.179, .179] 80% of the time"), and original supplemental Table S3 lists the realised *n* for every study. The opening clause also echoes this reproduction's own "prior to opening the raw data" (Protocol Registration), so it lends the authors' margin a pre-data status it does not have. The sentence was added in 6D (S01); the rest of the new explanation of the margin and the equivalence rule matches the registered rule in `protocol/tier1_plan.md`.
- Fix: delete "Before opening their data," and, if a lead-in is wanted, say the bound was computed for their pooled sample (*n* = 1,417).

### G2 · §3, paragraph 4 (p. 4) · Garbled sentence on how the original scripts were rerun

- Quote: "needed only local path edits; our runner evaluated focal analyses in order and replaced overflowing seeds so isolated non-focal errors never affected focal values (Supplement Section B)."
- Problem: three slips from compressing the post-6B paragraph. (a) The rerun did not replace seeds: Supplement Section B (p. S12) says the original-code fits "retained the scripts' prior and seed arguments", with rstan drawing fallback seeds, and that the fixed replacement seed belongs to the registered checks. (b) "so" makes seed handling the reason the non-focal script errors did not matter; the reason is that the runner logged them and continued. (c) "needed only local path edits" again reads as a clean end-to-end run, the point 6A raised as E10; Supplement Section B states that the runner "did not execute every script linearly from top to bottom".
- Fix: one sentence saying that the scripts needed only path edits to their local copies, that the runner evaluated the focal analyses in source order and continued past isolated errors in non-focal code, none of which affected a focal value, and that the rerun kept the scripts' own seeds. Drop the seed clause if length is a concern.

### G3 · §4.1, paragraph 2 (p. 5) and Table 2 note (p. 6) · Rescaled Bayes factor labelled as the original

- Quotes: "The original conclusion rested on an omnibus four-indicator null Bayes factor (BF₀₁ = 104.31)"; "Parenthetical values show originally printed Bayes factors before Study 4 rescaling."
- Problem: 104.31 is the reference value after Study 4 rescaling; the value the original conclusion rested on is the printed 79.27 (both in the §4 opening paragraph and in Table 2, row 3). The post-6B sentence read "corrected 104.31; printed 79.27", and 6D dropped the labels. The Table 2 note has the same slip in general form: in rows 1 and 2 the parenthetical is "(joint BF₀₁ = 104.31)", which the note tells the reader is the originally printed value.
- Fix: give both values with their labels in the §4.1 sentence, and narrow the note to the values marked "printed".

### G4 · §2, paragraph 4 (p. 2) and AI Authorship statement (p. 10) · Boundary breach of the external review dropped from the main text

- Quotes: "An external paper-only review (ReviScope) was also audited at the tool-log level before planning (Supplement Section E)."; "with an independent external paper-only review (ReviScope) audited at the tool-log level before planning (Supplement Section E)."
- Problem: both sentences now state the review as paper-only and omit what the audit found. Supplement Section E (p. S32) reports "a partial boundary breach": one verification session read the original Study 1 R script, and its six findings were kept out of planning. 6A raised exactly this as E19 (HARD), and the post-6B text carried it in both places. 6C asked for the audit counts and log detail to leave the main text (S04, S26), not the disclosure.
- Fix: one clause in §2, for example that the review had a paper-only remit, that the audit found one session had read the original Study 1 script, and that its six findings were excluded from planning (Supplement Section E). The AI Authorship statement can then say "an external review with a paper-only remit" and keep its pointer.

### G5 · §3, paragraph 1 (p. 3) · Counts of non-reproducible values do not add up as worded

- Quote: "29 flags reflected only a generic label mismatch in our own target table; once harmonised, 24 met tolerance and 1 became a minor deviation (diagnostic agreement 293 of 342). By contrast, 40 targets (36 direct failures plus 4 harmonised Bayes factors) showed that"
- Problem: four of the 29 still fail after the label is harmonised, because their models did not converge (Supplement Section D, p. S32: "4 remained Not reproducible due to convergence failures"). They are therefore not "only" a label mismatch, and the paragraph counts them on both sides of its artefact-versus-substance split (29 + 40 against the 65 announced one sentence earlier). The numbers themselves are right (269 + 24 = 293; 36 + 4 = 40).
- Fix: say that 29 flags involved the label mismatch, of which 24 then met tolerance, 1 became a minor deviation and 4 still failed convergence checks; then that those 4 and the 36 direct failures are the 40 targets showing non-convergence in the authors' own pooled models.

### G6 · Abstract, sentence 1 (p. 1) · Misplaced attribution

- Quote: "In their abstract, Ballinger and Crocker (2021) analysed 2008–2018 General Social Survey trends (Study 1), five vignette experiments (Studies 2–6), and a seven-study internal meta-analysis (*N* = 1,998). They concluded that"
- Problem: the location marker is attached to the wrong verb. The authors did not analyse anything in their abstract; the abstract is where the conclusions listed in the second sentence are stated. The post-6B opening read "In its abstract, ... reported that".
- Fix: move the marker to the second sentence ("Their abstract concluded that ..."). This removes two words, so the abstract stays within 250 (246 rendered now).

## 2. What was checked and holds

**Numbers and labels.** About 60 printed statistics in the abstract, §§3–4, Table 2 and both figure notes were matched to `results/tier1/*.json`, `results/tier2/*.json` and `results/concordance.json`: every Bayes factor in the main text (including the BF₀₁ values 6D converted from BF₁₀ in §4.2: 0.63, 14.89 to 20.10), the pooled common-slope and random-slope estimates and intervals, the two-stage estimates and τ values, the survey slopes with Kenward–Roger and CR2 intervals, wave means, degrees of freedom, ceiling shares and the Study 7 order contrast. All agree at printed precision. No point estimate is confused with an interval bound: the belonging estimate (0.197) is above 0.179 and its interval [0.092, 0.302] spans it; the identity-concerns estimate (0.343) is above Study 4's 0.161 and its lower bound (0.147) is below it, as the text says. The count of moderation comparisons in §4.2 (three of eleven converged; eight failed, as itemised) matches the saved comparison statuses, which settles round-2 finding S11. Abstract, Table 2 and body agree apart from G3.

**Key findings survived trimming.** Present with estimates, scope and live uncertainty: bias expectations and belonging against the 0.179 SD margin, with both intervals spanning it; the Study 4 identity-concerns contrast, attributed correctly (scale and correlations the authors', between-policy test ours); the loss of strong null support for political-ideology invariance, stated as a conditional association and not as moderation or a causal effect; group valuing rising while minority valuing, White inclusion and White valuing stay open; explicit exclusion in Study 6 with its single-study and post-assignment caveats; and both survey trends with their three limits.

**Sensitivity counter-evidence survived.** The results that cut the other way are all still reported: the joint null Bayes factor rising under random slopes (247.92), null support staying above 10 in Studies 2, 3 and 5 and just above it in Study 6 under the narrower prior, ideology invariance at BF₀₁ = 307.81 under that prior, strong null support retained in the Study 6p pilot and Study 5 for the all-inclusive contrast, performance expectations inside the margin on the common slope with the random-slope qualifier now in §4.1, §5 and §6 (round-2 finding S10), and the stress and all-positive priors reaching moderate support for neither hypothesis.

**Code-correctness notes survived.** The three verified author-code errors and their mechanisms, the two harmless reporting mismatches with the checks that show them harmless, the missing GSS weights and Hispanic-origin field, the absence of third-party software bugs, and the "consistent with omitted parentheses, though preprocessing scripts were not released" hedge are intact. G2 and G5 concern the wording around them, not their substance.

**AI authorship, CRediT and Social Impact.** AI authorship is introduced in §2, the statement is brief and points to Supplement Section F, and Table S21 gives model-by-role CRediT. Social Impact and Responsibility still covers both the original claims and the risks of this AI-authored reproduction, including the caution against reading coding errors as misconduct. G4 is the one gap.

**Jargon and category words.** No formal verdict category is used as a prose word in the main text, and no internal claim or check ID appears in it. None of the vocabulary flagged in round 2 remains ("native", "delivered", "gate", "frame", "anchor", "cells", "legs", "locked", "oriented", "unfloored", "clean-room"). Spelling is British throughout the main text; the only US spellings in the supplement are inside verbatim quotations, reference titles and CRediT role names. The frozen plan wording in Tables S3, S5 and S6 is now marked as such.

**Visual sanity.** No clipped, overlapping or illegible exhibit on any of the 48 pages. Figures 1 and 2 and Tables 1 and 2 are legible, with titles above and notes below. Table S10 is now eight clean landscape pages with no overprinting; Table S11 prints its thresholds. No prime-apostrophe defect (no "′" character in either PDF), no unresolved citation or cross-reference, and the only placeholders are the intended human sign-off fields. Supplement tables are numbered S1–S22 and its pages S1–S37, distinct from the main article.

## 3. Optional, not counted

1. §5, paragraph 1 (p. 8): Stevens et al. (2008) is cited among "earlier evidence that multicultural framing elicits threat", although the Introduction correctly presents it as theoretical work. Moving the citation or writing "earlier theory and evidence" would keep the two consistent.
2. §5, last sentence (p. 9): "verifying national trends with full GSS design weights and Hispanic-origin codes, requires new empirical data" merges two needs. Only the workplace question needs new data; the survey check needs the fuller public GSS file.
3. Table S21 (pp. S34–S35): the rows for this gate and the cold replay read "Assigned (post-polish verification)" and should be updated when those steps complete, so the table is true at release.

GATE: MICRO-FIX (6 items)
