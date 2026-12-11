# Blind editorial evaluation: Paper 1 vs Paper 2 (Ballinger & Crocker, 2021, robustness reproduction)

Judge: Claude Opus 5.5, blind. Sources read: the four candidate PDFs. Ground truth used: `intake/paper.pdf` (the original authors' supplement was used only to check the Study 7 design), `protocol/tier1_plan.md`, `protocol/checks.json`, `results/verdicts.json`, `results/concordance.json`, `results/tier1/T1-01…T1-09.json`, `results/tier2/T2-01–T2-02.json`, `review/step4_code_audit.md`, `review/judgements.json`. Page locators below are PDF pages of the candidate manuscripts (M) and supplements (S).

**Verified in both papers (no defect):** pooled belonging 0.20 [0.09, 0.30] and bias 0.17 [0.06, 0.27] (T1-03); random-slope BF₀₁ 104.31 → 247.92 (T1-05); prior calibration 31.05 → 3.11 and 104.31 → 8.96, Study 6 10.07, Study 2 58.67 (T1-02); identity concerns 0.34 [0.15, 0.54], BF₁₀ 34.19 and 55.30 (T1-09); ideology mixture 3,987 → 2.26, bias component 0.104 [0.030, 0.178] with BF₁₀ 1.60 = BF₀₁ 0.63, and the other components BF₀₁ 14.89–20.10 = BF₁₀ 0.050–0.067 (T1-04); status threat 850.40 → 5.64 (T1-04 cells); AIM 703.80 → 5.95, 218.51 → 1.76, 1,127 → 29.42 (T1-08); Study 5/6 exclusions 1,450 → 1,992, 93.48 → 477.73, and exclusive-vs-standard BF₁₀ 96.44 → 53.96 with n 160 → 145 (T1-07); Study 4 "Z" column SD range 0.87–2.29 (T1-01 unit gate; note that `verdicts.json` choice B1 quotes 1.15–1.98, but T1-01 supports both papers); 112 age-89+ records and 6,172/6,195 vs 6,233/6,258 rows (T2-01); party-by-time joint F(2, 6246) = 16.61 with an omitted linear term at p = .820 (step4 B12).

**Reproduction counts.** The concordance gives 269 Exact / 3 Minor / 5 Material / 65 Not reproducible. Harmonising the T2-02 method labels moves 24 values to Exact and 1 to Minor; 40 values remain flagged on convergence (36 direct + 4). Every one of those 40 matches numerically. So Paper 1's "333 of 342 numerically (270 + 63), 4 minor, 5 counts, 40 convergence-flagged among the 333" and Paper 2's "269 (233 + 36) within tolerance, 3 minor, 5 counts, 65 flagged → 293 harmonised, 40 convergence" are **both arithmetically correct**. They differ only in framing (see dimension d).

---

## 1. Cold title and abstract head-to-head

**Winner: Paper 2, narrowly.**

- **Paper 2's title** ("Multicultural Vignettes Raise Anticipated Bias and Lower Belonging") is a concrete, declarative finding. **Paper 1's title** ("Challenging Null Threat Claims for White Respondents") describes a stance rather than a result.
- **Paper 2's abstract** reads in a clean order: what the original claimed (listed claim by claim, with N = 1,998), what was done, the three coding errors named, the headline estimates, the equivalence result ("exceeds … at its point estimate while both intervals span it … leaving practical size uncertain"), then the secondary updates and what remains unresolved. A reader comes away with one clear takeaway.
- **Paper 1's abstract is more accurate and fairer, but much harder to read.**
  - Strengths:
    - It gives the reproduction count (333/342 numerically).
    - It states what the coding errors did and did not change ("revised scaling and single-study supplemental all-inclusive contrasts rather than headline threat tests"). Paper 2's abstract lists the errors without their consequences.
    - It labels Study 4 identity concerns a "same-sample shift".
    - It ends with a balanced synthesis: not threat-free, but modest threat alongside stronger valuing of group differences.
  - Weaknesses:
    - The prose is very dense. Constructions such as "challenge null threat against the 0.179 SD margin", "exclude zero and cross it, establishing neither absence nor effects beyond it" and "removes strong null support for ideology invariance alongside a larger bias contrast at higher measured conservatism" need re-reading.
- **Paper 2's abstract defects:**
  - It attributes "increasingly supported affirmative action" to the original abstract, which actually says "diversity policies that explicitly recognize group memberships".
  - It presents identity concerns as "strong threat evidence" without saying they come from the same sample.
  - It replaces the reproduction count with "most single-study and survey targets reproduced within tolerance", which undersells the pooled numerical agreement.

Net: Paper 2 gives the sharper standalone takeaway. Paper 1 is more calibrated on reproduction and non-independence. Sharpness decides this round, narrowly.

---

## 2. Residual substantive and accuracy defect ledger

### Paper 1

1. **M p.8, Section 4.4: unnumbered, uncaptioned table.** The four-row "Analytical basis / Pooled threat BF₀₁ / Study 4 threat BF₀₁" table has no number, title or note. This is an APA exhibit defect.
2. **M p.2 and S p.S23: "A partial tool-log audit verified 95 outcome-blind findings".** Paper 2's supplement describes a full audit ("inspected every tool call") that documented a *partial boundary breach*. Paper 1 seems to have moved "partial" from the breach onto the audit, which suggests the audit was incomplete. I could not verify this against the allowed sources, so it is plausible rather than confirmed.
3. **M p.9, Discussion: wording can overstate size.** "Generic multicultural wording raises anticipated bias and reduces belonging *across* the 0.179 SD design-sensitivity margin" can be read as "beyond the margin". Both intervals span the margin, and the bias point estimate (0.17) sits below it.
4. **M p.9–10, Social Impact: weak moderation evidence elevated.** "Genuine trade-offs, especially around anticipated bias among more politically conservative respondents" builds on an ideology-by-policy component with BF₁₀ = 1.60 (anecdotal). The moderator was also measured after treatment in Studies 2–6, which the paper itself flags on p.7.
5. **M p.6–7, Section 4.2: confused causal phrasing.** "Averaging the four single-indicator interaction Bayes factors … *reflects* a larger … bias contrast at higher measured conservatism" says the averaging procedure reveals the interaction. The interaction estimate comes from the bias component fit, not from the averaging.
6. **M p.1, abstract: grammar and density** ("challenge null threat against the 0.179 SD margin"). This is a readability problem, not a factual one.
7. **M p.5, Figure 1: label collision.** The "Study 4 margin (0.161)" label crowds the identity-concerns row and dashed line. The study-level open circles are informative but visually busy.
8. **M p.2–3: too much procedure in the main text.** The "four decision yardsticks" paragraph and the split-chain/ESS/bridge-sampling list front-load procedure, which slows the narrative. This is bloat rather than error.

No numerical, unit, baseline or construct-referent errors were found in Paper 1. Specifically:

- It keeps the printed (79.27), released-script rerun (80.08), registered released-units refit (87.53) and rescaled (104.31) bases distinct.
- It refuses to compute a shift across mismatched units for group valuing (1.06 vs 0.74).
- It labels Table 9's .18/.21 as a "mixed raw-and-SD basis".
- It describes White inclusion as "inclusion of Whites as a group in the company's diversity definition".
- It says plainly that identity concerns are "not independent of the four core indicators".
- It labels the party-by-time F-test as a retrospective audit diagnostic (Table S5 row B12) that did not decide the rating.

### Paper 2

1. **M p.7, Section 4.4: construct referent error.** "White respondents *felt* 1.26 … points less included on the 1–7 scale." The Tukey test uses the item "the extent to which **Whites were included in CCG's definition of diversity**" (original PDF p.43; the Study 6 result on original PDF p.71 says "participants felt *Whites* were less included"). That is perceived group inclusion in the company's diversity definition, not personal felt inclusion.
2. **M p.4, Results lead-in: baseline mislabel.** "Pooled threat rose from printed 79.27 (**87.53 on unrescaled rerun**)." The released-script rerun gave 80.08 (T2-02). 87.53 is the *registered refit* on released Study 4 units, with different seed handling (T1-01 anchor).
3. **M p.4: change attributed to rescaling without a valid comparison.** "Rescaling Study 4 … shifted … political-ideology moderation from 1,872.98 to BF₀₁ = 3,987." The released-units ideology refit failed convergence (T1-04 `mod_pol/anchor` infeasible), so no paired comparison isolates the rescaling effect. The printed-to-refit gap also includes software, seed and Monte Carlo variation. Paper 1 states this limitation explicitly (M p.6).
4. **M p.7, Section 4.3: subtraction across units.** "Rescaling Study 4 lowered the pooled group-valuing estimate by **0.32 points** from the original unmatched-unit value of 1.06." The difference is taken across non-commensurable units (mixed raw/SD vs SD) and labelled "points".
5. **M p.5, Section 4.1: unit error.** "Rescaled bias and belonging slopes closely match Ballinger and Crocker's Table 9 (**.18 and .21 SD**)." Table 9 is on the mixed raw/SD basis; the released-units estimates are 0.180/0.207 per T1-03 `delivered`. Calling them SD is wrong, and "match" conflates the two bases.
6. **Study 4 identity concerns: non-independence not disclosed.**
   - Abstract (p.1): "showed strong threat evidence".
   - M p.8, Discussion: "Corroborating evidence … reinforces that conclusion".
   - Tables 1–2: "direct identity-threat measure" / "Separate direct threat outcome".
   - In fact the same respondents answered the scale, it correlates r = .82 with bias expectations (original footnote 12), and the authors used it to validate the four indicators. The paper never says it is non-independent. "Direct" is also an editorial upgrade the authors did not make.
7. **M p.8, Section 4.5: post-hoc diagnostic presented as confirmation.** "A joint two-degree-of-freedom test **confirms** that support trajectories differed across party identification (F(2, 6246) = 16.61 …)." This is an unregistered audit diagnostic computed after unsealing (step4 B12). The paper never labels it retrospective or says it did not decide the rating; "confirms" overclaims.
8. **M p.1, abstract: misattributed quotation.** "Their abstract concluded that White Americans increasingly supported **affirmative action**." The original abstract says "diversity policies that explicitly recognize group memberships". Paper 1 correctly notes that the abstract broadens two specific items.
9. **M p.6, Section 4.2: Study 7 mislabel.** "though the **largest interval** (0.10, 95% CI [−0.12, 0.32] SD for political ideology)". All three order-contrast intervals have about the same width (≈0.44 SD; T1-04 `study7_counterbalance`), and the measured-after intervals are wider (ideology 0.20 [−0.25, 0.66]). It is the largest *point estimate*, not the largest interval.
10. **M p.3: reproduction counts framed against the authors.** "The remaining 65 values flagged as not reproducible…" leads to "40 values that failed convergence in the authors' pooled models". The paper never says that these 40 match the printed values numerically. Readers may count them as non-reproductions. The abstract omits the count altogether.
11. **M p.2: unattested oversight claim.** "With human oversight **limited to repository sponsorship and sign-off**" states the scope of human oversight while the CRediT and Conflicts sections are still `[[HUMAN SIGN-OFF]]` placeholders. Paper 1 says these attestations "remain pending".
12. **M p.5, Table 2: confusing column labels.**
    - The "Original specification" column repeats the rescaled estimates for the equivalence rows (the same values as "Registered check").
    - It lists rescaled BF₀₁ = 3,987 as the "original specification" for ideology.
    - For pooled minority valuing it shows "Bayesian model failed convergence" without the authors' printed .30.
13. **Formal claim ratings missing from the main text.** Fragile / Indeterminate / Untested / Qualified (`verdicts.json`) never appear in the manuscript; they are only in the supplement. A reader of the article cannot see the registered verdict for any claim.
14. **M p.3: ambiguous referent.** "Both reporting mismatches proved harmless" follows a paragraph that lists three mismatches (GSS weights/Hispanic codes, Savage–Dickey vs bridge, HDI vs ETI). "Both" is ambiguous, and the GSS omission was not shown harmless.
15. **M p.4: layout.** About half the page is blank before Figure 1.
16. **Supplement layout (S pp. 5–11 and others).** Wide multi-column specification tables (Tables S5–S6) are set in portrait with very narrow columns, producing very tall rows and mostly empty columns such as Standing, Estimand and Blinding. The supplement runs to 37 pp versus Paper 1's 27, and has no figure.

---

## 3. Dimension-by-dimension scorecard

| Dimension | Paper 1 | Paper 2 | Winner |
|---|---|---|---|
| (a) Title and abstract | 6 | 8 | **Paper 2** |
| (b) Scientific accuracy and semantic integrity | 9 | 6 | **Paper 1** |
| (c) Narrative clarity, readability, pacing | 6 | 8 | **Paper 2** |
| (d) Fairness and calibration to the original authors | 8.5 | 7 | **Paper 1** |
| (e) Main-text exhibits | 7.5 | 7 | **Paper 1** (narrow) |
| (f) Supplement usability and layout | 7.5 | 6.5 | **Paper 1** |
| (g) AI authorship, provenance, Social Impact | 8 | 7 | **Paper 1** (narrow) |
| (h) Overall journal readiness | 7.5 | 6.5 | **Paper 1** |

**(a) Title and abstract: Paper 2.**
- For Paper 2: a declarative, informative title; a logically ordered abstract; a clear equivalence statement; unresolved targets named.
- Against Paper 2: the abstract misattributes "affirmative action", omits the same-sample caveat on identity concerns, and gives no reproduction count.
- Paper 1 has the better content (333/342, consequences of the coding errors, a nuanced closing synthesis), but it is too dense to scan.

**(b) Accuracy and semantic integrity: Paper 1, clearly.**
- Paper 1 keeps all four BF bases distinct (its unnumbered table, M p.8).
- It refuses the cross-unit group-valuing subtraction.
- It labels Table 9 values as mixed-unit, uses the correct group-inclusion referent, discloses identity-concern non-independence, and labels the party-by-time test as retrospective.
- Paper 2 has six substantive accuracy or semantic defects (ledger items 1–7): a personal-vs-group inclusion error, a mislabelled rerun baseline (87.53), an unsupported claim that rescaling moved the ideology BF, a cross-unit 0.32 "points", Table 9 values called "SD", identity concerns presented as independent corroboration, and a post-hoc F-test that "confirms".

**(c) Narrative clarity: Paper 2.**
- Paper 2 has plainer sentences and declarative section headings ("Multicultural Wording Raises Anticipated Bias and Lowers Belonging").
- It explains the equivalence rule once and clearly (M p.2) and uses Table 2 as a navigable key-comparisons map.
- Its Discussion paragraph on the practical size of a 0.20 SD shift is exemplary.
- Paper 1 front-loads procedure (four yardsticks, convergence criteria, seed handling) and stacks qualifiers ("exclude zero and cross the margin without establishing effects reliably beyond it").

**(d) Fairness and calibration: Paper 1.**
- Paper 1 leads with numerical agreement (333/342), separates the 40 convergence flags from non-reproduction, and explains the 29 label-mismatch flags as metadata only.
- It credits the authors' printed Table 9 shifts and their p.78 caution in the Introduction and in Section 4.1.
- It calls unit-normal priors "an equally defensible choice rather than a statistical error".
- One possible overreach: its "Studies 4–5 shorthand overstated" remark is fair but pointed.
- Paper 2 has one excellent fairness sentence ("This reversal reflects the decision criterion rather than a change in the underlying estimates"). Against that:
  - its title presents an effect the authors already printed as if it were new;
  - it frames 65 values as "flagged as not reproducible";
  - it misquotes the original abstract;
  - its Table 2 omits the printed minority-valuing .30.

**(e) Main-text exhibits: Paper 1, narrowly.**
- Paper 1's Figure 1 adds study-level points, so heterogeneity is visible. Its Table 2 is a fully self-sufficient claim → original basis → finding → formal rating map, which is the key exhibit for a reproduction journal.
- Against Paper 1: the unnumbered table, and a crowded label in Figure 1.
- Paper 2's Figure 1 is cleaner and more polished. Its Table 2 is readable, but has no formal ratings and a confusing "Original specification" column.
- Figure 2 is effectively identical in both papers. Paper 2's caption usefully explains why n < 10,269.

**(f) Supplement: Paper 1.**
- Paper 1: 27 pp, with wide tables in landscape (16 of 27 pages) and a study-level Figure S1. It is tighter and easier to scan.
- Paper 2: 37 pp. It has real navigation assets (a crosswalk table of codes to plain-English labels, Table S7 sample flows, Table S12 REML, Table S15 Study 7 diagnostics). But it sets wide spec tables in portrait with very narrow columns, which wastes pages, and it has no figure.

**(g) AI authorship, provenance and Social Impact: Paper 1, narrowly.**
- Paper 1 states the ReviScope OSF/Study 1 script access explicitly in Section 2, again in Social Impact and again in CRediT. It describes human attestations accurately as pending, and in Social Impact gives the 19 of 55 unresolved comparisons.
- Paper 2 discloses the breach in Section 2 and in Supplement E (in more detail, including the session ID and the Ballinger 2018 thesis). But its CRediT omits the breach, and it asserts the scope of human oversight before attestation.
- Paper 2's Social Impact is the more useful for practitioners (local evaluation of wording, over-trust in automated verdicts, misconduct misreading). Paper 1's overweights the conservatism trade-off.

**(h) Overall journal readiness: Paper 1.**
- For *Replication Research*, factual and semantic integrity and visible registered verdicts come first. Paper 1 needs light editing: number the table, ease the density, and tone down the Discussion and Social Impact phrasing.
- Paper 2 needs about seven substantive corrections before an accuracy reviewer would pass it, plus the formal ratings added to the main text.

---

## 4. Final blind verdict

**Winner: Paper 1. Gap: Moderate.**

**Top 3 reasons Paper 1 wins**

1. **Semantic and numerical integrity.**
   - All four BF bases are kept distinct (printed 79.27 / rerun 80.08 / registered refit 87.53 / rescaled 104.31).
   - No cross-unit arithmetic.
   - Correct construct referents (inclusion of Whites as a group; Table 9 values as mixed-unit).
   - It explicitly declines to attribute the 1,872.98 → 3,987 ideology change to rescaling.
2. **Calibrated treatment of secondary evidence.**
   - Study 4 identity concerns are explicitly "same sample … not independent of the four core indicators".
   - The party-by-time F-test is explicitly a retrospective audit diagnostic that did not decide the rating.
   - The ReviScope OSF access is disclosed in three places.
3. **Fair, transparent reproduction accounting and visible verdicts.**
   - 333/342 numerical agreement is kept separate from 40 convergence flags and 29 metadata flags.
   - The formal registered ratings (Fragile / Indeterminate / Untested / Qualified) appear in main-text Table 2 and match `verdicts.json` exactly.

**Top 3 things the losing Paper 2 did better (to combine)**

1. **Readability and structure.** A declarative title and section headings, a cleanly ordered abstract (original claims → methods → errors → estimates → equivalence → unresolved), a single plain statement of the equivalence rule (M p.2), and the "reversal reflects the decision criterion rather than a change in the underlying estimates" framing. Paper 1 should adopt this register and trim its procedural front-matter.
2. **Interpretive paragraphs and Social Impact.** The Discussion paragraph on what a 0.20 SD belonging shift means in a brief vignette, and the practitioner-facing Social Impact (local evaluation of wording, over-trust in automated verdicts, misconduct misreadings), are stronger than Paper 1's.
3. **Exhibit and supplement navigation assets.**
   - A cleaner Figure 1.
   - A Table 2 that reads as a key-comparisons map; Paper 1 should keep its ratings column alongside it.
   - The Figure 2 caption explaining n < N.
   - The supplement's crosswalk of codes to plain-English labels and its dedicated REML and Study 7 counterbalance tables (S12, S15).
   - The more specific Study 7 timing result ("no order difference excluded zero", once relabelled as the largest *estimate*).

STATUS: ok
