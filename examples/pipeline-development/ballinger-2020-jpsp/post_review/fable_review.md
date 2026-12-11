# Post-release review: `ballinger-2020-jpsp` article and the style and editorial rubric

Reviewer: Claude Fable 5.2 (review sub-agent). Date: 2026-12-11.
Reviewed at `study/ballinger-2020-jpsp` HEAD `4f8b8d1` (release 2). No repository file was edited.

**Method.** I read `manuscript.pdf` (11 pages) and `supplement.pdf` (37 pages) cold, as text and as rasterised pages, and wrote down my findings before opening any prior review. Only then did I read `rubrics/style_and_editorial.md`, `scripts/audit_prose.py`, `BRIEFS.md` Steps 5–6E, the three editorial review files, both dispositions, the three superseded gate reports (from git history), `results/verdicts.json`, `results/prose_audit.json` at four commits, `results/concordance.json` and the relevant pages of `intake/paper.pdf`. I did not re-run any analysis. Numbers I traced between the main text and Supplement Tables S10–S16 agree. Temporary page images were deleted.

## Summary

**The paper is accurate, careful and fair in tone, but it is not publication-ready.** I would return it as a major revision. Five problems carry that verdict:

1. **The title and framing claim as the reproduction's finding a sentence the original authors printed.** Ballinger and Crocker wrote that the multicultural condition "increased Whites' expectations of encountering bias and reduced their feelings of belonging" (accepted manuscript p. 78). The reproduction's contribution is interpretive: their headline conclusion does not follow from their own estimates.
2. **The reproduction accounting misleads against the original authors.** All 36 values counted as "not reproducible" for convergence match the printed values. They were flagged because the reruns had 1, 2 or 14 divergent transitions, with R-hat at 1.00. The main text never says so. Of the 65 values reported as not reproducible, 60 match what the authors printed.
3. **Three of six formal ratings rest wholly or largely on that same zero-divergence rule,** which the main text neither states nor justifies.
4. **A reader cannot recover the claim-by-claim outcome from the main text.** The six focal claims are never listed and the ratings appear only in Supplement Table S3. This is the rubric's doing.
5. **The prose is still a dense ledger,** and the supplement is 37 pages of narrow-column frozen text with no figure.

**The rubric's central weakness is that its automated half measures nothing that mattered.** `prose_audit.json` read 0 hard / 0 soft after Step 5, after 6B, after 6D and at release, while human-style review found 26, then 28, then 8 defects. The judged half is a list of scars from earlier studies. It does not say what a reader must be able to do with the paper.

**Most of the churn was self-inflicted by the review design.** Step 6B resolved accuracy findings by propagating each fix across four to six sections (main source words 5,736 → 6,890). Step 6C then had to demand the repetition be cut. Step 6D cut it back to 5,744 words and in doing so introduced six accuracy regressions, including one invented fact. The main text ended at its Step 5 length after two full rewrites.

### Decisions to review

These proposals reverse or relax choices that look deliberate, so they need Lukas's call rather than routine adoption:

- **Allow one claim-level summary exhibit in the main text** (proposal A5). It relaxes rubric §2.5, which keeps all formal ratings in Supplement A.
- **Separate numerical agreement from diagnostic eligibility in reproduction counts** (A4). It changes how the headline reproduction rate is reported, and touches `result_contract.md`.
- **Move the structural edit ahead of the accuracy audit** (B1). It reorders Step 6.
- **Cut the banned-phrase list and sentence-length targets from the rubric** (C1, C2). They found nothing at any stage here.

---

# Part 1 — Peer and editorial review of the finished paper

## 1.1 Overall verdict

**Readability.** Section headings state findings, the tone towards the original authors is neutral, and sensitivity results that favour the original conclusions are kept. Those are real strengths. But a typical Results paragraph carries six to ten statistics, the decision rules are packed into two prose paragraphs, and the main text uses three pooled sample sizes and four values of the same Bayes factor without reconciling them.

**Scientific clarity.** The core argument is sound and simple: the pooled intervals for bias expectations and belonging exclude zero, the omnibus Bayes factor that outvoted them is sensitive to prior width and to the number of free slopes, and a direct identity-concerns measure in Study 4 points the same way. The paper obscures this by leading with a margin comparison that adds almost nothing (M3) and by reporting procedural failures as open scientific questions (M2).

**Journal readiness.** Not ready. Beyond the issues below, five `[[HUMAN SIGN-OFF]]` placeholders remain in the rendered PDF by design, so it cannot be submitted as rendered.

## 1.2 Major / substantive

### M1. Title and framing present the authors' own printed result as the reproduction's discovery
*Topics: title and abstract; fairness.*

- **Locator:** Title; Abstract sentences 4–5; Discussion paragraph 1 (p. 8).
- **Quote:** "Multicultural Vignettes Raise Anticipated Bias and Lower Belonging"; "relying on a wide-prior omnibus Bayes factor across four indicators masked them."
- **Diagnosis.** The original Results state the finding in almost the title's words and add that "the effect sizes were relatively small which warrants caution regarding their practical significance" (p. 78). The reproduction's §4.1 concedes the point: "This reversal reflects the decision criterion rather than a change in the underlying estimates." So the title announces a result that is not new, and "masked" contradicts the Introduction, which says the authors "noted these credible pooled shifts". The title also omits who anticipates bias. Read cold, "raise anticipated bias" suggests bias against minorities. It omits that respondents were White and that the vignette bundled cultural recognition with considering ethnicity in employment decisions, which makes anticipated bias close to a manipulation check.
- **Direction.** Title the reproduction's actual contribution: the original no-threat conclusion is not supported by the original pooled estimates, among White respondents, in a vignette. Say in the abstract that the two shifts were printed and acknowledged by the authors. Replace "masked" with a statement that the headline conclusion did not reflect them. "Substantially revises their theoretical picture" is too strong for one rating of Fragile, one Qualified and four unresolved or untested.

### M2. "Not reproducible" is applied to values that reproduce
*Topics: clarity of statistics; fairness; supplement.*

- **Locator:** §3 paragraph 1 (p. 3); Supplement Table S10 (pp. S15–S22); Table S3 "Reproduced" column.
- **Quote:** "The remaining 65 values flagged as not reproducible stemmed from two overlapping sources"; "40 values that failed convergence in the authors' pooled models".
- **Diagnosis.** In `results/concordance.json`, all 36 values flagged for convergence agree with the printed values at printed precision or within Monte Carlo tolerance. Example: coworker-race belonging slope, printed −.08, rerun −0.085. The diagnostics behind the flags are 1 divergent transition (need to belong), 2 (minority valuing) and 14 (coworker race), with R-hat between 1.000 and 1.0005. The fourth family, political ideology, had one divergent transition in the null model. A further 29 flags are, in the paper's words, "a generic label mismatch in our own target table". So 65 of 342 values are reported as not reproducible, and 60 of them match the printed values (36 flagged for convergence, 24 for the label). One more is a minor deviation. Four Bayes factors stay flagged for convergence after the label is harmonised, and only one of those differs materially from print (coworker race: 154.08 against 92.82). A reader, and certainly the original authors, would take "65 values flagged as not reproducible" at face value. The official rate of 269/342 (79%) understates numerical agreement, which is 329/342 (96%) on the saved values.
- **Direction.** Report numerical agreement first, in one sentence with one denominator. Report diagnostic flags separately, with the rule and the size of the failure ("1 to 14 divergent transitions; R-hat ≤ 1.001"). Move the pipeline's own label mismatch to the supplement. It is not a finding about the original article.

### M3. The headline rests on a margin comparison that carries little information and is mislabelled
*Topics: yardsticks and effect sizes.*

- **Locator:** Abstract sentence 5; §2 paragraph 5 (p. 2); §4.1 paragraph 1 (p. 5); Table 2 rows 1–2.
- **Quote:** "Reduced belonging exceeds the authors' 0.179 SD equivalence margin at its point estimate while both intervals span it, contradicting the no-increase claim while leaving practical size uncertain."
- **Diagnosis.** Three problems.
  1. *Attribution.* The authors reported 0.179 as the "maximum ROPE" their interval "could fall beyond … 80% of the time" (p. 75): a design-sensitivity bound. Calling it "the authors' equivalence margin" gives it a purpose they did not give it. The post-6B text said "design-sensitivity margin", which was more accurate. Step 6D unified the name and picked a less accurate one.
  2. *Information.* A design-sensitivity bound is roughly the smallest effect the design can detect. An estimate whose interval just excludes zero will sit near that bound almost by construction. "Exceeds the margin at its point estimate" therefore adds little to "the interval excludes zero".
  3. *Knife edge.* Belonging (0.197) fails the rule and bias expectations (0.168) only weaken it. The categorical difference turns on 0.018 SD either side of a bound both intervals span. What contradicts a claim of "no increase" is the interval excluding zero. The margin is not needed for that.
- **Direction.** Lead with the plain fact: both intervals exclude zero on estimates the authors printed. Present the margin comparison second, named for what it is, as calibration of size. Explain in one clause why the rule is called one-sided (Table 1), since the main text never does.

### M4. Three formal ratings depend wholly or largely on a convergence rule the main text never states
*Topics: scientific clarity; fairness.*

- **Locator:** §2 (p. 3) "Every Bayesian fit had to pass automated convergence checks (Supplement Section C)"; §4.2 paragraph 2; §4.3; Discussion paragraph 3 (p. 9).
- **Quote:** "Unresolved convergence failures in pooled Bayesian models for White inclusion, White valuing, minority valuing, and most moderators leave key pillars of the nonzero-sum framework open."
- **Diagnosis.** The rule (R-hat ≤ 1.01, effective sample size ≥ 400, zero divergent transitions) appears only in Supplement Table S1. It makes 19 of 55 comparisons infeasible. It decides the Indeterminate rating for the group- and minority-valuing claim outright and is the main driver of the other two (White inclusion and valuing; moderation), where one comparison each is also unresolved on its Bayes factor. Zero divergences in 20,000 draws is strict. A domain reader will ask why the team did not refit with a tighter prior on the group-level SD or a non-centred parameterisation, and the paper's answer (it was not registered) sits in the last Discussion paragraph. The sentence quoted assigns to the original framework an openness that comes from the reproduction's own procedure. The paper has usable evidence for these claims (two-stage estimates, single-study Bayes factors) and reports it, but as a footnote to the procedural failure.
- **Direction.** State the rule and the size of the failures in the main text. Say plainly that these claims are unresolved for a procedural reason. Lead §4.3 with what the two-stage and single-study estimates show. Consider one clearly labelled exploratory refit; that is a pipeline decision, not a prose fix.

### M5. No claim-by-claim outcome in the main text
*Topics: narrative flow; main exhibits.*

- **Locator:** §3 opening "All six focal claims"; Table 2; Supplement Table S3.
- **Diagnosis.** The six claims are never enumerated in the main text. The abstract paraphrases five conclusions; the supplement splits one into two. The ratings (Qualified, Fragile, Indeterminate ×3, Untested) appear only in Table S3. Table 2 lists eleven comparisons without saying which claim each bears on or what it implies for that claim. The §2 rules ("passes", "fails", "weakens", "unresolved") therefore land on nothing. The abstract says the Study 6 result "retained strong threat evidence" while its formal rating is Untested, and nothing in the main text prepares the reader for that gap.
- **Direction.** One compact table early in Results: each original claim in plain words, what the reproduction found, and its status. This is the single most useful exhibit the paper lacks. It is a rubric-induced omission (Part 2, A5).

### M6. A selective-reporting observation is presented one-sidedly and its provenance is unclear
*Topics: fairness; clarity of statistics.*

- **Locator:** §4.5 paragraph 3 (p. 8); Supplement Table S6 row B12; Table S19.
- **Quote:** "printed only the non-significant quadratic term (*p* = .068, p. 16), and omitted the linear term."
- **Diagnosis.** The sentence invites the inference that the omitted term was significant. The Step 4B audit records the linear interaction at *p* = .820. The original sentence was about whether the quadratic trend was moderated, which is a coherent if incomplete choice. The joint test reported next (*F*(2, 6246) = 16.61) is a legitimate correction, but:
  - it was computed by the Step 4B auditor in an ad hoc script, after registration;
  - it is not one of the two retrospective diagnostics listed in Supplement D;
  - Table S19 lists "Joint and party-stratified tests of Study 1 moderation" under proposals *not run*;
  - the manuscript obtains the number by regular-expression parsing of a free-text judgement string (`b12_summary()` in `setup.R`).

  "Static code inspection before registration uncovered" describes when the omission was noticed, not when the test was run. The item is also filed as the third of three "limits" on the survey trends, which it is not.
- **Direction.** Give both individual terms, quote what the authors wrote, state that the joint test was run after registration and by which step, list it with the retrospective diagnostics, and reconcile Table S19.

### M7. The abstract places the coding errors where they read as the cause of the reversal
*Topics: title and abstract; fairness.*

- **Locator:** Abstract sentences 3–4.
- **Quote:** "uncovering three coding errors: unstandardised Study 4 outcomes, unfiltered subsets in Studies 5–6, and a mis-coded all-inclusive contrast. Across six pooled experiments, multicultural wording lowered belonging".
- **Diagnosis.** The errors are named immediately before the headline, with no consequence attached. The body shows that correcting the Study 4 scaling *raised* the pooled null Bayes factor (79.27 → 104.31), that the exclusion order left the Study 5–6 results intact, and that only the contrast coding mattered, for a secondary claim. An abstract-only reader will assume the errors produced the reversal.
- **Direction.** Attach the consequence in the same sentence: none of the three changes the headline threat estimates; one weakens a secondary null.

## 1.3 Moderate / reader experience

### R1. §3 is bookkeeping, not a result
- **Locator:** §3 paragraphs 1 and 4 (pp. 3–4).
- **Quote:** "Once harmonised, 24 met tolerance (diagnostic agreement 293 of 342), 1 became a minor deviation, and 4 still failed convergence checks. Combining those 4 targets with the 36 direct failures gives 40 values".
- **Diagnosis.** Eleven counts in one paragraph (342, 37, 233, 36, 269, 3, 5, 65, 29, 24, 293, 1, 4, 40). The reader cannot extract a reproduction rate. "We found zero bugs in third-party software" answers a question no reader asked; it is a mandated field (rubric §2.7) reported as a sentence. The runner's behaviour ("evaluated focal analyses in source order … continued past isolated non-focal errors") is supplement material.
- **Direction.** Three sentences: what reproduced, what did not and why, and the three code errors. Everything else to Supplement B.

### R2. Three pooled sample sizes and four values of one Bayes factor
- **Locator:** Abstract (*N* = 1,998); §2 p. 2 (*n* = 1,417); §4.1 (*n* = 1,354); §4 opening (p. 4).
- **Quote:** "pooled threat rose from printed 79.27 (87.53 on unrescaled rerun) to BF₀₁ = 104.31".
- **Diagnosis.** The three sample sizes are reconciled only in Table S7. Supplement Table S10 gives the script rerun of the same Bayes factor as 80.08, so "87.53 on unrescaled rerun" looks like a contradiction; it is the registered reference refit. The final gate noted this as optional and it shipped. The reader also has to hold "five experiments", "seven-study meta-analysis" and "six pooled experiments" without being told that the pilot lacks one indicator.
- **Direction.** One sentence on the sample flow; one sentence that names the printed, rerun and corrected values and says which the text uses from then on.

### R3. Table 2 shows no change in its two headline rows, and its baseline shifts by row
- **Locator:** Table 2 (p. 6).
- **Quote:** rows 1–2: "0.20 [0.09, 0.30] SD (joint BF₀₁ = 104.31)" against "0.20 [0.09, 0.30] SD (≥ 0.179 SD; CI spans margin)".
- **Diagnosis.** The "Original specification" and "Registered check" columns hold the same estimate, because the check changes the decision rule, not the estimate. "Original specification" means the corrected reference in most rows and the uncorrected value in the group-valuing row ("1.06 [0.92, 1.20] (raw and SD units)", which is opaque). The table does not say which claim each row tests.
- **Direction.** One kind of quantity per column. For a rule-only check, show the original decision and the new decision. Add a claim column or fold the table into the claim summary proposed in M5.

### R4. Table 1 role labels contradict their own note
- **Locator:** Table 1 (p. 3), column "Role".
- **Quote:** "Core / Sensitivity"; note: "Core checks test focal claims without changing the target estimand; sensitivity checks address secondary claims, changed estimands, or separate outcomes".
- **Diagnosis.** The note defines the two as exclusive; two rows carry both. The "Scientific justification" column mostly describes what the check does ("Restores within-study SD units…"), not why it is warranted. The table takes two-thirds of a page before any result.
- **Direction.** Split dual-role rows by claim or footnote them. Merge the two middle columns or make the third argue the case.

### R5. Figure 1 does not show the evidence a meta-analytic headline needs
- **Locator:** Figure 1 (p. 5); Supplement Table S14.
- **Diagnosis.** The figure is legible and well labelled. It shows pooled estimates only. Table S14 shows that Study 4 is the only study whose intervals for bias (0.29) and belonging (0.30) exclude zero, and that all six point estimates for belonging are positive. That pattern is the natural exhibit for "across six pooled experiments" and it is in no figure. Study 4 is also the source of the "corroborating" identity-concerns result, so the corroboration is not independent; the Discussion ("Corroborating evidence … reinforces that conclusion") does not say so. The supplement contains no figure at all.
- **Direction.** A per-study forest plot for the two headline indicators with the pooled row, in the main text or the supplement. Note that the identity-concerns result comes from the same Study 4 participants.

### R6. Pipeline process occupies the Methods
- **Locator:** §2 paragraph 4 (p. 2); AI Authorship statement (p. 10).
- **Quote:** "An external review (ReviScope) operated under a paper-only remit and was audited at the tool-log level before planning."
- **Diagnosis.** "ReviScope" is undefined and uncited. "Paper-only remit", "tool-log level", "synthetic-data auditing" and "raw data stayed sealed" are insider terms. "T3 Code" appears in the statement without explanation. The disclosure of the boundary breach is right to keep; its wording is not reader-facing.
- **Direction.** One plain sentence: an automated external review saw only the published article; one of its sessions also read an original script, so its findings were excluded from planning.

### R7. Results are repeated in the Discussion and again in Social Impact
- **Locator:** Discussion paragraph 1 (pp. 8–9); §6 paragraph 1 (p. 9).
- **Quote:** "lower performance expectations stayed inside the 0.179 SD equivalence margin under the common-slope model (though the random-slope interval extended slightly past it), and coworker negative affect remained uncertain" (§5); "lower performance expectations stayed within the equivalence margin under the common-slope model (while the random-slope interval extended slightly past it), coworker negative affect remained uncertain" (§6).
- **Diagnosis.** Near-verbatim repetition, 35 words each. It is the residue of a HARD finding (6C S10) that the qualifier was missing in both places; the fix added it to both. The missing GSS weights and Hispanic-origin field are likewise stated three times (§3, §4.5, §5).
- **Direction.** Social Impact should not restate results. State each qualification once, where the result is reported.

### R8. Social Impact does not address the misuse its own title invites
*Topic: AI authorship and Social Impact.*

- **Locator:** §6 paragraph 2 (p. 9).
- **Quote:** "This AI-authored robustness reproduction carries distinct social and epistemic responsibilities."
- **Diagnosis.** The paragraph is generic to any AI-authored reproduction. The specific risk here is that a headline reading "Multicultural Vignettes Raise Anticipated Bias and Lower Belonging" will be quoted against diversity statements without "White respondents", "anticipated", "one vignette" or "a fifth of a standard deviation". The section does not confront that, and the title makes it worse.
- **Direction.** Name the foreseeable misreading and what the data do not license. Cut the general statements about automated workflows.

### R9. Page locators point to a document most readers do not have
- **Locator:** Introduction paragraph 2 (p. 1).
- **Quote:** "Page locators throughout this article cite PDF pages of Ballinger and Crocker's accepted manuscript (submitted May 2020; published 2021 …), whose pagination differs from the journal issue. Citations to the authors' online supplement refer to PDF pages of their released supplemental tables file."
- **Diagnosis.** Two housekeeping sentences sit inside the motivating argument. A reader holding the journal article (pp. 1231–1260) cannot follow "p. 78".
- **Direction.** Use structural locators (table, study, section, footnote) that work in both versions. Move the pagination note to a footnote or the Statements.

### R10. The supplement is hard to use
*Topic: supplement usability.*

- **Locator and evidence:**
  - Tables S3, S5 and S6 put frozen registered text in columns four to five words wide. Table S6 runs five pages for twelve rows; Table S3 repeats the same threat paragraph under four claims.
  - Table S3: "Withstood 0 of 4 core checks" for claims where the checks were infeasible, not failed. A reader will take it as four failures.
  - Table S11 repeats "F1: The listed fits failed the sampler diagnostic gate after the registered refit." nineteen times.
  - Displayed tables use machine labels: `weakened_smaller`, `does_not_hold`, "meta wval", "mod ntb", "ethid", "0/0".
  - Table S22 lists some 200 pinned R packages over two pages, including `googledrive`, `rvest` and `forecast`.
  - Section A opens with about 500 words of rule definitions in code literals, and with a sentence explaining its own table numbering.
  - Table notes patch the frozen text they sit under ("Frozen B1 basis text quotes the 1.15–1.98 SD range …; observed SDs span 0.869 to 2.287").
  - Page S14 is almost blank; S13 is half blank.
- **Diagnosis.** The Table S1 crosswalk and the landscape concordance table are good. The rest reads as a dump of pipeline state. The frozen-text tables create their own corrections.
- **Direction.** Reader-facing tables in plain language; the registered text verbatim in one appendix or by link to the tagged release; repeated statuses as a keyed note; the package list in the repository.

## 1.4 Minor / polish

| # | Locator | Quote or observation | Direction |
|---|---|---|---|
| P1 | p. 4 | About 60% of the page is blank; Figure 1 floats to p. 5. Results opens with a paragraph, not the figure. | Let the figure break or move the paragraph. |
| P2 | Abstract; §2; §4.1 | "9 pre-registered robustness checks", "Across 6 pooled studies" beside "six pooled experiments", "eleven registered", "zero bugs", "0 unavailable records". | Words below 10 except with units. |
| P3 | Throughout | "(0.20, 95% CI [0.09, 0.30] SD)": unit after the bracket; "CI" used for both credible and confidence intervals. | Unit after the estimate; say once which intervals are credible. |
| P4 | Main text | "equivalence margin" appears about 9 times, mostly as the full phrase "the authors' 0.179 SD equivalence margin". | After the definition, "the margin". |
| P5 | §4.1 (p. 5) | "reduced belonging fails the no-increase claim" | An indicator cannot fail a claim. |
| P6 | §4.3 (p. 7) | "lowered the pooled group-valuing estimate by 0.32 points from the original unmatched-unit value of 1.06" | Say the original mixed raw and SD units. |
| P7 | §4.4 (p. 7) | "It also carries no core check on the original target estimand because comprehension exclusions condition on post-assignment responses." | Plain statement of what was and was not tested. |
| P8 | Discussion (p. 9) | "priors avoiding divergent geometry near zero between-study variance" | Plain wording. |
| P9 | Discussion (p. 9) | "aligns closely with"; "warrants measured interpretation" | Both sidestep banned stock phrases ("aligns with", "warrants caution") by one word. |
| P10 | §4.5 (p. 8) | "from 2008 to 2014 (−0.11 to −0.07 SD …)" reads as a range; the 2012 mean is about −0.02. Noted by the final gate; shipped. | Give the four means or say "between". |
| P11 | References (pp. 10–11) | No hanging indent; "(3rd edn)"; single quotation marks in the Plaut et al. title. | APA 7. |
| P12 | Table S21 | Roles 7 and 6E read "Assigned (post-polish verification)" in the released supplement. | Render status at release or drop the column. |
| P13 | Table S3, row C4 | "selection screens.." | From frozen text; fix at source. |
| P14 | Supplement §§C, D | Bold phrases inside running paragraphs ("**own saved implementation**"). | Review-fix residue; remove. |
| P15 | Figure 1 | Legend entries run together; grey panel on a white page. | Spacing; white background. |
| P16 | Figure 2 | Two colours for two panels with no meaning; no fitted trend although the text is about linear trends. | One colour; add the fitted line. |
| P17 | `manuscript/figures/*.png` | Tracked, in the manifest, and stale: "Harm margin (0.179)", "colorblind", in-figure title. The rendered figures differ. "Harm margin" is the framing 6A ruled out (E01). | Regenerate or remove. |
| P18 | Both PDFs | `pdfinfo` reports "Suspects object is wrong type (boolean)". | Low priority; check the PDF tagging output. |
| P19 | Protocol Registration | "on 2026-12-09" in running prose. | "9 December 2026". |

---

# Part 2 — Sharpening `rubrics/style_and_editorial.md`

## 2.1 Diagnosis

**The rubric describes defects seen before, not what a reader must be able to do.** Its judged criteria carry the examples of earlier studies: "joint significance", "floor effects", "bias-corrected vs. percentile intervals", "draw gate", "calling method dependence seed noise", "comparing mediators to outcomes". A new study produces new defects of the same families, and the rubric has no general statement that would catch them. This run's new instances were an undefined yardstick, three baselines for one statistic, and reproduction counts that mix agreement with eligibility.

**It breaks its own rules.** §2.11 is one item of about 260 words covering length, APA exhibit format, Quarto syntax, helper-function names, supplement placement and AI authorship. The rule that formal ratings stay in Supplement A is stated in §2.5, §2.11, §3 (HARD list), the A5/A9/A10 row and M8, and again in the Step 5, 6C and 6D briefs. The rubric asks authors to "state a point once".

**Its rules conflict, and the conflicts were resolved by repetition.**

| Rule | Conflicting rule | What happened here |
|---|---|---|
| §2.8 "At most one qualification per claim"; "state a point once" | §3 HARD: prose that loses scope or contradicts reported numbers | 6C S10 flagged a missing qualifier in two sections; the fix repeated it in both (R7). |
| §2.5 no formal ratings in main text; do not "anchor the main Results on a mechanical verdict table" | M1 "the summary table says what was tested"; M11 abstract-only recovery | No claim-level exhibit in the main text (M5). |
| §2.9 prose only in Introduction, Results, Discussion; density limits | §2.6 explain every test; §3 HARD "missing operational details" | Decision rules packed into two paragraphs; supplement grew 63% in 6B. |
| §2.11 "Open Results directly with Figure 1" | Need to explain baselines first (6C S09) | Results opens with a baseline paragraph; 60% blank page. |

**The automated half has no discriminating power.** `results/prose_audit.json` at four commits:

| Commit | Stage | Hard / soft | Rendered main words | Independent review at that stage |
|---|---|---|---|---|
| `d31dcee` | Step 5 draft | 0 / 0 | 4,731 | 6A: 26 findings, 20 HARD |
| `981723c` | After 6B | 0 / 0 | 5,199 | 6C: 28 findings, 19 HARD; abstract 283 words; supplement 110 pages |
| `a9d2d7f` | After 6D | 0 / 0 | 4,639 | 6E: 6 regressions |
| `628d299` | Release | 0 / 0 | 4,711 | This review |

The script checks stock phrases, mean sentence length, exact duplicate sentences and literal category words. The author clears those before submitting, so it always passes. None of the defects any reviewer found is of a kind it measures.

## 2.2 Residual defects and why nothing caught them

| Residual defect (Part 1) | Why it survived |
|---|---|
| M1 title claims a printed result | §3 HARD covers a title "stronger or weaker than the registered rules license". Nothing asks whether the headline is the reproduction's own contribution. 6A judged the title "supported". |
| M2 "not reproducible" for matching values | §2.7 separates printed precision from tolerance. Nothing separates numerical agreement from diagnostic eligibility. 6A E18 saw the distinction ("A convergence gate explains an eligibility decision, not the source of any numerical gap") but the rubric gave no rule to apply to the headline count. |
| M3 margin mislabelled | 6A E01 required it not be presented as an established harm threshold. 6C S01 required one name. 6D chose the name. No rule says a yardstick's name must match its provenance. |
| M4 gate unstated in main text | §2.6 asks for plain explanation of each test "introduced". The gate is never introduced in the main text, so the rule did not fire. |
| M5 no claim-level outcome | Required by §2.5. |
| M6 one-sided omission claim | M5 (fairness) asks for exact attribution. Nothing requires the omitted statistic, or the registration status of a number computed during audit. |
| M7 errors read as cause | §1 lists abstract parts but not that a named error carries its consequence. 6C S02 asked for the errors to be named; nobody asked for their effect. |
| R3, R4 table design | The rubric specifies exhibit format (titles above, note below) and nothing about content. |
| R5 no study-level display | "One enlarged, legible headline figure" is the only content rule. |
| R7 near-duplicate | The audit matches exact sentences only. |
| R10 supplement | The only supplement criteria are "every section cited" and "operational details present". Both push volume up. |
| P9 phrase evasion | The regex matches the exact phrase. |
| P10, P12, P13, and the 87.53 label | The final gate listed them as "optional, not counted". Fixing them would have triggered a fourth gate round, so they shipped. |

## 2.3 What caused the churn

**Step 5 → 6A (26 findings).** Most were overstatements and misattributions in the first draft: "unreported" scale (E02), "required conservatism to moderate all four indicators simultaneously" (E03), "Generic multicultural statements cannot be treated as threat-free" (E04), "Every pooled Bayesian model … failed" (E07), "missing parentheses" as fact (E11), a Bayes factor printed as a 42-digit number (E13). The Step 5 brief says "First outline … what a reader should now believe", but the outline is not saved or checked, and the brief gives no instruction to define yardsticks, baselines or attributions before drafting. Six further findings (E13, E15–E18, E26) and part of E08 asked for more operational detail in the supplement.

**6B (accuracy revision).** The disposition shows each finding applied across many sections: E02 "across §§1, 2, 4.1, and 5"; E01 "Abstract; §1; §4.1; §5; Fig. 1 note"; E04 "Abstract; §4.1; §5; §5.1". Main source went from 5,736 to 6,890 words and the supplement from 2,768 to 4,510. New internal vocabulary entered to carry the distinctions 6A asked for ("native", "delivered-basis", "gate", "frame").

**6B → 6C (28 findings).** By my reading, most of the nineteen HARD findings were consequences of 6B or problems of structure that predate it: repetition (S03: "credited four times"), protocol detail in the main text (S04), buried results (S05, S13, S14), vocabulary (S07), three values for one Bayes factor (S09), the 81-page table (S17). The structural ones (section order, where each claim is assessed, the yardstick definition) were visible in the Step 5 draft and could have been fixed before any accuracy work.

**6D → 6E (three micro-fix rounds).** Cutting 1,150 words produced six regressions:

- G1: an invented fact ("Before opening their data, Ballinger and Crocker (2021) simulated…");
- G2: a garbled sentence on seeds;
- G3: the corrected Bayes factor labelled as the original;
- G4: the external-review disclosure that 6A had required (E19), dropped;
- G5: counts that no longer added up;
- G6: a misplaced attribution.

The fix for G5 created R1. A further full read found R2. Each gate was a fresh full read, and a strong reader finds something on every full read, so the loop had no natural end. The rubric allows "at most one micro-fix"; there were three.

**Net effect.** The main text returned to its Step 5 length. The qualifications added in 6B and partly removed in 6D were then restored one at a time in 6E.

## 2.4 Proposals

Each proposal gives (a) the gap, (b) evidence from this run, (c) proposed wording or change, and (d) priority. All are written to apply to any social or behavioural science study.

### A. Add

**A1. Define every decision yardstick before the first result. Priority: High.**
- (a) §2.6 asks for explanation of tests "introduced" but has no rule for the thresholds, margins and benchmarks that decide outcomes.
- (b) 6C S01: the margin was "named seven ways" and never explained. After the fix it carries a name its originators did not use (M3). G1 invented its timing.
- (c) *"Every threshold, margin or benchmark that decides an outcome is defined once, before the first result that uses it, in at most three sentences: what the number is, who set it and for what purpose, and what counts as meeting it. It has one name, used everywhere. The name describes its origin accurately: do not give a quantity a purpose its originators did not give it. Report the plain result (direction, estimate, interval) before the comparison with the yardstick."*

**A2. One name per recurring quantity; one labelled baseline per statistic. Priority: High.**
- (b) 6C S09: one Bayes factor with three values and two directions. G3: corrected value labelled original. The residual 80.08 versus 87.53 (R2). Three pooled sample sizes.
- (c) *"Before drafting, list each quantity that recurs (yardsticks, samples, model versions, outcome names) with its one reader-facing name. Where the same statistic exists in several versions (as printed, as rerun, after a correction), one sentence introduces the versions and says which the text uses from then on; every other mention is labelled. Where sample sizes differ between analyses, one sentence or a small table reconciles them."* Save the list with the outline (B2) so reviewers check against it.

**A3. Fix at the canonical location. Priority: High.**
- (a) "State a point once" exists (§2.8) but binds only the first draft. Nothing governs how a revision applies a finding.
- (b) 6B dispositions list four to six locations per finding; 6C S03 then removed the repeats.
- (c) *"Each fact, qualification and credit has one home: the place its result is reported. A review finding is resolved there. Other sections refer to it or omit it; they do not restate it. A disposition that changes more than two locations for one finding says why. A main-text revision is length-neutral unless the finding is an omission: added detail goes to the supplement."*

**A4. Separate numerical agreement from diagnostic eligibility. Priority: High.**
- (a) §2.7 covers printed precision versus tolerance only.
- (b) M2: 65 values "not reproducible", of which 60 match the printed values and one differs materially.
- (c) *"Report computational reproduction as numerical agreement: how many values match as printed, how many within tolerance, how many differ. Report separately any values whose rerun failed a diagnostic rule, with the rule and the size of the failure, and say whether those values nonetheless agree numerically. Never call a numerically matching value 'not reproducible' without that statement. Bookkeeping artefacts of this pipeline are not findings about the original article; they go in the supplement and stay out of headline counts. When a diagnostic rule decides the outcome of any focal claim, state the rule and the size of the failures in the main text."* Companion change needed in `result_contract.md` so the counts exist as typed fields.

**A5. Give the reader the claim-level outcome in the main text. Priority: High. Decision to review.**
- (a) §2.5 bans formal ratings and any "mechanical verdict table" from the main text.
- (b) M5.
- (c) Keep the ban on rating words in running prose. Replace the table ban with: *"The main text contains one compact claim summary: each focal claim in plain words, what the reproduction found, and its status. Formal rating labels may appear in that table only, each defined in its note. The abstract's account of each claim must be consistent with its status."* `verdicts.json` already holds a `takeaway` per claim that could seed the middle column.

**A6. The headline must be the reproduction's own contribution, with population and design. Priority: High.**
- (b) M1, M7.
- (c) *"The title and the abstract's main result state what this reproduction adds. If the headline estimate was already printed or acknowledged by the original authors, say so and frame the update as one of interpretation or decision rule. The title names the population and the kind of evidence where omitting them changes the meaning. An error named in the abstract carries its consequence for the conclusions in the same sentence."*

**A7. Evidence standard for reporting-omission and error claims. Priority: Medium.**
- (b) M6.
- (c) *"A statement that the original authors omitted, mis-reported or mis-coded something gives: what they wrote (quoted or closely paraphrased, with locator); every statistic needed to judge it, including the omitted one; and the consequence for their conclusion. Any number computed after registration is labelled as such in the sentence that reports it and listed with the retrospective diagnostics. No manuscript number is parsed from free text."*

**A8. Exhibit content rules. Priority: Medium.**
- (a) The rubric specifies format only.
- (b) R3, R4, R5, P1.
- (c) *"A table column holds one kind of quantity. A comparison table shows a difference in every row: where a check changes the decision rule and not the estimate, show the two decisions. Category labels within a column are mutually exclusive. Each exhibit states its sample size and can be read without the prose. When the headline is a pooled estimate, a main-text or supplement figure shows the contributing studies. No page is left more than a third blank by a float."*

**A9. Supplement readability standard. Priority: High.**
- (a) Current criteria reward volume.
- (b) R10; 110 pages after 6B, 37 at release.
- (c) *"The supplement is written for a reader, not exported from pipeline state. Reader-facing tables use plain labels; machine labels appear only in a crosswalk. Registered or frozen text is reproduced verbatim in one appendix or linked to the tagged release, not used as table cells; reader-facing summaries may then be accurate without correcting notes. A status sentence that repeats is given once as a keyed note. Listings longer than two pages that a reader will not read (lockfiles, value ledgers) are repository files with a pointer. A count such as 'withstood k of n checks' distinguishes failed from not evaluable."* Add a page budget (for example 25 pages excluding one landscape ledger) as an advisory metric.

**A10. Discussion and Social Impact content. Priority: Medium.**
- (b) R7, R8.
- (c) *"The Discussion interprets; it does not repeat estimates that Results carry. Social Impact and Responsibility restates no results. It names the most likely misreading of this article's own headline and what the evidence does not license, and it is specific to this study."*

### B. Restructure

**B1. Do the structural edit before the accuracy audit. Priority: High. Decision to review.**
- (a) Structure is reviewed in 6C, after accuracy fixes have been written into the old structure.
- (b) §2.3 above: six regressions from restructuring accuracy-final text.
- (c) Either a light structure check on the Step 5 outline and first draft (section order, where each claim is assessed, the claim summary, the term list, yardstick definitions, exhibit plan), or swap the order: structure and parsimony first, accuracy second, then a sentence-level polish that may not alter listed statements (B3).

**B2. Make the outline a saved, checked artefact. Priority: Medium.**
- (c) Step 5 writes a short outline file: ranked findings, the claim summary, the term and baseline list (A2), the yardstick definitions (A1), the exhibit plan. 6A's abstract-only read is followed by a check of the draft against the outline.

**B3. Protected statements. Priority: High.**
- (b) G3, G4, G5: qualifications required by 6A were lost in 6D.
- (c) 6B ends its disposition with a list of statements that later editing must not drop or change in meaning (disclosures, qualifiers, labelled values). 6D may reword them. 6E checks that list and the diff since 6B, not the whole paper.

**B4. Make the final gate diff-scoped and let it close small items. Priority: Medium.**
- (b) Three rounds; four known defects shipped as "optional".
- (c) *"6E reviews the changes since the accuracy-final version and the protected statements. Mechanical items (a label, a status word, punctuation) are fixed by the coordinator and verified by diff. A micro-fix is re-checked by diff only."* Remove "at most one micro-fix" from the rubric or make it true.

**B5. Reorganise the rubric itself. Priority: High.**
- (c) Four short parts: (1) what the reader must be able to do (the tests in A1–A6 stated as outcomes); (2) what goes where (main text, supplement, repository); (3) the HARD definition, kept as the present one-sentence test, with families of defect and no study-specific examples; (4) the checklist. State each rule once. Have the briefs point to the rubric and stop restating it.

### C. Cut or relax

**C1. Cut the banned-phrase list from the rubric and demote it in the audit. Priority: Medium.**
- (b) Zero hits at any stage. Two evasions shipped (P9). It trains avoidance of strings.
- (c) Replace with one sentence: *"No stock phrases or filler; a reviewer who finds one flags it as SOFT."* Keep the regex as an advisory count if wanted.

**C2. Replace global sentence-length targets with a local density measure. Priority: Medium.**
- (b) Mean 21–22 words and 5% over 35 words at every stage, including the one 6C called "a ledger". 6C's own split found 14% over 35 words and 34 sentences with two or more parentheticals.
- (c) Drop "mean ≤ 26 words, ≤ 25% over 35 words" from §2.9. Use statistics per paragraph (§2.5, audit item 4) as an advisory, and keep "one numeric parenthetical per sentence where a table carries the numbers".

**C3. Allow a table or list for decision rules. Priority: Low.**
- (c) *"Decision rules, sample flows and similar enumerations may be a small table or list in Methods."*

**C4. Remove implementation detail from the style rubric. Priority: Medium.**
- (c) Helper-function names (`tbl_registered_checks()`, `repro_exact_printed()`), Quarto div syntax and file paths move to the template documentation.

**C5. Relax the mandated Table 1 and "open Results with Figure 1". Priority: Low.**
- (b) R4, P1.
- (c) *"List the registered checks with their rationale in a table; with more than six checks it may sit in the supplement with a two-sentence summary in the main text. Place the headline figure with the first result."*

**C6. Report null results of mandated checks in a clause or the supplement. Priority: Low.**
- (b) "We found zero bugs in third-party software."
- (c) Amend §2.7: the three-way separation is required in the supplement; the main text reports only the non-null parts.

**C7. Rewrite "at most one qualification per claim". Priority: Medium.**
- (c) *"State each qualification once, where its result is reported. A later mention of the result either refers back or is cut; it does not appear unqualified."*

**C8. Prefer structural locators. Priority: Low.**
- (b) R9.
- (c) *"Cite the original by table, study, section or footnote. Use page numbers only for quotations, and state the edition in a note outside the Introduction."*

**C9. Loosen the abstract template. Priority: Medium.**
- (b) About 70 of 244 words restate the original abstract; four interval estimates, three Bayes factors and a margin; method nicknames ("single-indicator moderation").
- (c) *"At most two sentences on the original study and its conclusions. At most two estimates with intervals. Every statistic is followed by its plain meaning. No method nicknames. One plain reproduction figure is allowed."* Drop the requirement to attribute each claim to its location within the abstract; a clause is enough.

**C10. Define one word-count method. Priority: Low.**
- (b) The audit counted 5,199 where 6C's plain count was about 5,600; the audit's abstract count (203) excludes inline values while the rendered abstract was 283 after 6B and unflagged.
- (c) Count rendered text only, for the abstract and the main text.

## 2.5 Companion gaps (outside the rubric)

### `scripts/audit_prose.py`

The script should measure things a competent author does not clear automatically. In rough order of value:

1. **Rendered abstract length and number count.** The 283-word abstract after 6B produced no finding.
2. **Supplement metrics.** Page count; pages per table; rows whose long cell text repeats; snake_case tokens in rendered tables; bold inside paragraphs; mostly blank pages.
3. **Near-duplicate sentences** by token overlap, not exact match (R7).
4. **Local density.** Statistics per paragraph and per sentence, reported for the worst five paragraphs.
5. **Pipeline vocabulary in the rendered main text.** A maintained list: "native", "gate", "frame", "cells", "legs", "anchor", "delivered", "locked", "runner", "target table", "harmonised". 6C S07 found these by reading.
6. **Repeated long phrases.** Any phrase of four or more words used six or more times.
7. **Mechanical typography.** Numerals below ten outside units; doubled full stops; stale status words ("Assigned", "pending"); "edn".
8. **Number provenance.** Fail when a helper derives a manuscript number by pattern-matching a prose field (`b12_summary()`, `b11_checked_count()` in this study's `setup.R`). Rule A1 ("no hand-typed digits") is currently satisfiable that way.
9. **Stale tracked figures.** Compare tracked figure files with those embedded in the render (P17).

Items 1, 3, 4, 6 and 7 need only the rendered text the script already reads.

### `BRIEFS.md`, Steps 5–6E

- **Step 5** is a single block of about 900 words that restates the rubric. Replace the restatement with the outline requirement (B2) and a pointer.
- **6A** makes "missing operational details in the supplement" HARD with no placement or format guidance, which is how the supplement reached 110 pages. Each finding should name the one location for its fix and whether it belongs in the main text, the supplement or the repository (A3).
- **6A's findings are terse to the point of ambiguity.** "Non-prescriptive" has been read as "telegraphic" (E12's quoted evidence is the two words "Original-code rerun"). Ask for one plain sentence stating what a reader would wrongly believe.
- **6B** should carry the length-neutral rule and produce the protected-statement list (A3, B3).
- **6D** both rewrites prose and builds the release package. The six regressions came from the first job. Consider separating them so the prose step can be re-run without touching packaging.
- **6E** reads the whole paper each time. Scope it to the diff and the protected list (B4).
- **Roles table.** Table S21 printed "Assigned" for steps that later completed. Render it from state at release, or drop the status column and leave status to `SIGNOFF.md`.

## 2.6 Suggested order of adoption

1. A4, A1, A2, A6 (they change what the next paper says, and each prevents a class of 6A finding).
2. A3, B3, B4 (they stop the 6B → 6C → 6D → 6E loop).
3. A5, B1 (after decision).
4. A9 and the audit items 1–4.
5. B5 with C1–C10 as one rewrite of the rubric, so the document shrinks while the rules above are added.

STATUS: ok
