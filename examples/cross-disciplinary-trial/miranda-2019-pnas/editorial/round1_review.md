# Round 1 editorial review

## 1. First reading of the abstract alone

I took the comparison to be between the published picture of cancers whose cells look less differentiated in their RNA profiles and what two fresh attempts could recover from accessible material. The clearest result is a difference among tumours of the same cancer type. Those scoring higher on this scale tend to have a weaker signal from immune cells that could attack them. Accounting for how much of the sample is cancer tissue leaves the pattern in place, so sample composition alone seems an incomplete explanation.

The outlook for patients and the diversity of tumour cells generally track the original findings, though the breadth of the survival result and the comparison of diversity across diseases look less secure. Separate analyses of viral sequences in tumours and antiviral activity in cultured cells point in a compatible direction. Some local comparisons are weaker and some observations could not be checked at all. None of this tells me whether the cancer cells themselves keep immune cells out.

I had to guess whether the two reconstructions agreed with each other, what the weaker correlations in the two named organs measured, and whether the missing records prevented a direct check of the immune-cell finding or affected only supporting evidence.

## 2. Claim-by-claim assessment

The title fairly limits the finding to within-cancer TCGA associations after purity adjustment. The abstract gives the main comparison, the partial reach of the reconstruction, the survival shortfall and the limit on causal interpretation. My first-reading questions about agreement and external comparisons are mostly answered in §3. I would not add a concordance scorecard or a list of further outcomes to the abstract.

- **C1, immune infiltration.** Miranda et al.’s inverse association with inferred lymphocyte enrichment recurs in 18 of 21 TCGA cancers on the same 8,353 tumours before and after pathology-purity adjustment, with 11 and 12 negative discoveries respectively, leaving direct staining confirmation unresolved. Section 4.1 and Figure 1 support this. The purity sensitivity analysis changes the contrast, explaining the absence of a core test in S3. The Discussion draws an additional conclusion about cancer-type differences that the data cannot support.
- **C2, heterogeneity.** Both DNA readouts reproduce positive patient-level and cancer-median associations with stemness, and both adjusted patient slopes survive flexible purity modelling, although switching callers on matched patients leaves much weaker evidence across the 11 cancer medians. Section 4.3 and Table 2 give the right direction and uncertainty. S9 also confirms the Thorsson median association. The Discussion appropriately limits the caller inference to measurement. The comparison between the sizes of two different changes needs narrowing.
- **C3, survival.** Higher stemness accompanies a higher pooled hazard and shorter median survival across every feasible strict ordering given the observed curves, but the same ten cancers show adverse associations before and after multiplicity adjustment, one short of the published majority, with no significant protective associations. Section 4.2 and Figure 1 support that distinction. The Discussion and §5.1 correctly leave changing hazards and incremental prediction open. A discovery count cannot establish how many underlying effects exist.
- **C4, proposed mechanism.** Signed estimates support Miranda et al.’s inverse bulk ERV pattern, and the inverse interferon-pathway score association persists at reduced magnitude after tissue adjustment in cultured lines, while the three pooled positive gene associations vary within groups and the malignant-cell correlations remain unverified. Section 4.4 and the Discussion keep mediation and functional inhibition unresolved. The correction concerns the directional interpretation of a permutation test. There is no evidence of an author-code fault.

## 3. Findings

### E01 — HARD · correct · manuscript.txt, Figure 2 title

The title reverses the regression. T1-07 fits each log₂(RPM + 1) response to stemness, site and immune score. The axis and note give the right units. Make the title identify ERV expression as the outcome and stemness as the predictor.
- Verbatim quote: "Signed partial slopes of stemness on 33 variance-filtered endogenous retrovirus loci in bulk TCGA tumours."

### E02 — HARD · delete · manuscript.txt, Discussion opening

The comparison of 21 cancer medians cannot rule out substantial between-cancer associations. T2-01, immune.first, gives a conditional 95% interval of −0.46 to +0.54. The plan explicitly leaves absence untested. Remove the inference about fixed tissue differences. The case for variation within cancer types comes directly from the stratified estimates.
- Verbatim quote: "Its absence across cancer-type medians further indicates variation among tumours within an organ site rather than fixed tissue differences."

### E03 — HARD · correct · manuscript.txt, §4.1

The displayed pair comes from the retrospective T2-01 rank calculation (P = .86244). The primary reconstruction in S9 supplies P = .86334. This distinction matters for provenance even though rounding barely changes the result. Use the original reconstruction’s evidence of an inconclusive comparison or identify the retrospective calculation at first use. Keep the published comparison on p. 9023 distinct from the matched purity analysis.
- Verbatim quote: "Across cancer medians, stemness and immune enrichment show no clear relationship (ρ = 0.04, P = .862), reproducing the original null finding on p. 9023."

### E04 — HARD · correct · manuscript.txt, §3, second paragraph

The historical manifest, specimen choices and assay overlaps are unknown (S9, TCGA total, Andor, Thorsson and Rooney rows). Neither reconstruction varies historical versus current processing on fixed inputs. T2-01 exchanges complete score vectors, bundling annotation and ordering. T2-03 isolates row order and ERV eligibility in CCLE. The cutoff changes discovery counts, not the fitted locus slopes. Separate the observed differences from conjectures about the original study. Mark any retained experimental comparisons of processing choices as retrospective at first mention.
- Verbatim quote: "Exact printed matches were fewer (42 of 92 in the primary implementation; 42 of 91 in the independent recode) because newer TCGA reprocessing produced larger eligible cohorts (8,381 vs. 8,290 tumours overall, with matching increases in heterogeneity and ERV overlaps)."

### E05 — HARD · correct · manuscript.txt, §4.3, second paragraph

The spline change uses 945 EXPANDS patients and 7,524 Thorsson patients. The caller change uses 888 paired patients. Comparing the impact of the changes as if tested head-to-head crosses samples and, for Thorsson, outcome units. Keep the two within-comparison conclusions. Table 2’s paired differences are valid. Attribute the halving to the caller switch within the 888. Restriction alone moves the EXPANDS slope from +0.300 to +0.330 (T1-03).
- Verbatim quote: "Measurement choice has a much larger impact than purity modelling."

### E06 — HARD · correct · manuscript.txt, Abstract, opening comparison

The original study measured an enrichment score for the Reactome interferon α/β signalling gene set (pp. 9025, 9027). Readers would infer that interferon itself was measured. Identify the pathway score as the IFN outcome throughout the abstract. The same distinction limits what cell lines tell us about signalling activity.
- Verbatim quote: "lower endogenous retrovirus and interferon expression."

### E07 — HARD · correct · manuscript.txt, §3, first paragraph

The 44 unavailable targets are correctly counted but incorrectly labelled as figure statistics and per-patient results. Of the 14 single-cell entries in concordance.json, ten are patient correlations and P values. Four count patients in the caption and text. The 30 staining entries likewise span text and figure locations. Attribute the totals to reported values concerning the two validation analyses, including repeated locations.
- Verbatim quote: "30 IHC validation statistics in Figures 3A–D and 14 lung single-cell per-patient statistics in Figure 6B"

### E08 — HARD · correct · supplement.txt, Section A, Table S4

All four rows reproduce the plan’s summaries (checks.json field text). None contains its source quotation (field quote). In particular, the authors’ “nearly all” on p. 9022 becomes “most”, and the reviewers’ operational majority risks being attributed to the authors. Put the source excerpts beside the existing page locators and keep the operational readings in the logic column.
- Verbatim quote: "Table S4 lists every focal claim verbatim with its source page"

### E09 — HARD · correct · supplement.txt, Section B, Table S8

The heading assigns registered sample sizes to the primary reconstruction. S9 and T2-04 give 943 primary Andor patients. T1-02 uses 945 and T1-03 pairs 888. For IFN, the primary column-derived tissue labels yield 1,018 eligible and 840 non-haematopoietic lines. T1-06 uses the annotation join, with 985 known sites among 1,048 lines, then 966 and 797. Identify the analysis behind each denominator. In the same flow table distinguish the GEO baselines (primary 566/197, independent 585/199 for colorectal/lung) and account for exclusions by assay, site and specimen class as promised in S16. The saved flow arrays supply those counts.
- Verbatim quote: "Primary reconstruction n"

### E10 — HARD · correct · supplement.txt, Section B, Table S9, Fig. 4 caption rows

Both reconstructions apply the text’s site-plus-purity model (p. 9023) to the abbreviated caption (p. 9025). The displayed P values could therefore be mistaken for an independent check of site-only adjustment. On the same 945 patients, T1-02, expands_slope.context.site_only, gives +0.188 [−0.040, 0.416], P = .105, versus +0.300, P = .006 with purity. Distinguish the caption interpretation, the literal site-only fit and the pooled panel correlation for each readout. Preserve the saved concordance labels. The authors’ actual caption specification remains unknown.
- Verbatim quote: "f4b_cap_p: P value in Fig. 4 caption for panel B, controlling for cancer type"

### E11 — SOFT · correct · manuscript.txt, §2, measures

The source signature contains 109 genes, but the registered TCGA scores use 103 mapped genes (T1-01, common.coverage). The independent TCGA recode maps 109. Distinguish the signature definition from actual coverage by removing the implication that every dataset used all genes. Leave the mapping ledger in C.
- Verbatim quote: "Throughout this article, stemness denotes their within-dataset standardised single-sample gene-set enrichment score calculated with GSVA"

### E12 — SOFT · correct · manuscript.txt, §4.2, design limits

Page 9028 describes residual inspection and the authors’ interpretation concerning long-term survivors. It does not state that no models were refitted. Attribute only the documented action to them. The seven stemness flags in T1-05 are distinct from fit failures, and the pooled flag comes from the separate primary reconstruction.
- Verbatim quote: "violations were inspected without refitting."

### E13 — SOFT · add_minimal · manuscript.txt, §4.4, gene profiles

Miranda et al. already displayed tissue- and cancer-specific associations beside the pooled columns in Fig. 6C–D (p. 9027). Credit that display and identify the added evidence as the quantified distribution of signs and false-discovery support. For CCLE CD276, none of the ten negative signs passed adjustment (S12). Mixed estimates alone cannot establish biological reversals or a compositional mechanism.
- Verbatim quote: "Pooled heatmap columns therefore blend within-lineage co-variation with between-tissue composition rather than demonstrating uniform within-group positivity."

### E14 — SOFT · add_minimal · supplement.txt, Section A, decision rules

The generic directional hierarchy is accurate. The six judged comparisons are delegated to external files, leaving readers unable to derive, for example, why all six gene profiles are indeterminate or how simultaneous ERV bounds establish breadth. Summarise the actual predicates in the check crosswalk, including sign, count and uncertainty rules, failed-site handling and the descriptive origin of the ERV majority threshold.
- Verbatim quote: "Judgement checks follow the exact locked textual predicates in protocol/checks.json and protocol/tier1_plan.md."

### E15 — SOFT · add_minimal · supplement.txt, Section C, operational results

S10 covers all 16 comparison cells, S11 all 21 sites and S12 all six aggregate profiles. The detailed results promised in the plan are more extensive. Supply compact linked tables from T1-01 (full-to-matched and paired differences), T1-02/03 (site medians and membership), T1-04 (witness orders), T1-07 (locus intervals and permutation uncertainty) and T1-08 (123 group estimates, P, q and differences). Define the model covariates, interval methods and sign-count endpoints alongside the tables. Clarify the difference between the T1-04 tied estimate using endpoint-complete patients and the S14 rank using all eligible tumours for median stemness.
- Verbatim quote: "Table S12 details the six immunosuppressive-gene profiles (T1-08)."

### E16 — SOFT · correct · supplement.txt, Section D, Table S14

The row-order comparison holds tissue effects fixed in 840 lines with column-derived labels (T2-03, models.nonheme). It is easy to read these slopes as alternatives to Table 2’s 797-line contrast. Identify the adjustment and sample. Give the interval basis for the displayed comparisons and the paired changes already saved, particularly the colorectal restriction (Δρ = +0.074, paired jackknife 95% interval +0.040 to +0.107). This isolates membership on frozen scores from the differences between separately scored implementations.
- Verbatim quote: "CCLE non-haematopoietic IFN slope (source order vs. mean-sorted rows)"

### E17 — SOFT · add_minimal · supplement.txt, Section F, Table S19

The table includes subsequent revision, final review, packaging and replay roles without showing which stages have actually run. Distinguish planned assignments from completed contributions at the reporting date. Keep human attestations pending.
- Verbatim quote: "Table S19: AI models, providers, effort settings, and CRediT contributions by pipeline role."

### E18 — SOFT · correct · manuscript.txt, §4.3, caller identification

The omission claim needs the source locator. The data-access paragraph on p. 9028 and Fig. 4A–B on p. 9025 leave the caller unidentified. The plotted range motivates a reconstruction choice and cannot establish which method the authors used. Retain that distinction.
- Verbatim quote: "Miranda et al. (2019) did not name which caller they used, though their plotted range matches EXPANDS."

### E19 — SOFT · correct · supplement.txt, Section C, Table S10

The Thorsson row combines an equality and an inequality. Both saved P values are below .001. Use a single inequality for each, and identify slope intervals as 95% t intervals in the table note.
- Verbatim quote: "+0.0240 [0.0200, 0.0281], P = < .001"

## 4. Verification and boundaries

I relied on the independent Step 4B audit for code written by this model family. I inspected selected implementation decisions for attribution and compared the reports with saved results. I did not rerun the analyses.

- **M1–M3.** Figure 1 maps the matched immune and age/purity-adjusted survival estimates correctly. KIRP is the sole additional pathology-adjusted discovery. The two twelve-cancer discovery sets agree. Figure 2’s 32 negative estimates, 30 negative upper limits and one small positive estimate agree with T1-07. Table 2’s shifts of −0.163 clones per stemness SD, −0.424 in rank correlation and +0.096 pathway-score SD per stemness SD use paired rows and common units within each comparison. The 44% reduction is relative to the unadjusted slope on those same 797 lines. The manuscript identifies TCGA reuse in the later signature study. The two DNA measures and other TCGA results concern overlapping populations.
- **M4–M5.** I checked S9 identifiers, printed values, both reconstructed columns and both classifications for 136 rows, all 16 S10 cell labels, S11’s 21 complete rows, and S12’s sign and adjusted-discovery counts from the six underlying profiles. S3’s ratings and S7’s counts match the saved verdicts and concordance. Both printed and tolerance counts are 42 for each reconstruction. No diagnostic failures were counted as matches. The permutation result is 1/1,001, below .001 before rounding. No Bayes factors, equivalence tests or triggered fallbacks apply. The directional issue is documented in the text on p. 9024, the triplot on p. 9026 and Methods on p. 9028. The triplot provides descriptive direction even though the P value cannot establish it.
- **M6–M8.** All eight registered checks finished on their primary routes. S1’s plan and checks digests agree. The two implementations reconstructed the Methods without released scripts. S13 includes all four retrospective tickets. None contributes to the formal ratings. The GEO full-cohort numbers agree at displayed precision with the independent reconstruction, and the frozen-score colorectal restriction is labelled exploratory. The external review was partial. The supplied record describes failed retrievals, ten pre-lock candidates and no post-lock routing or established breach. The human sign-off fields remain open. The structural dashboard passes. All 18 cited DOIs have verified entries in the supplied reference record. I found no evidence of values scraped from prose in the packet. Report helper sources and raw external-access logs were outside the 6A packet, so binding and access assessments rely on the recorded checks.

### Files opened

Paths are relative to the study unless otherwise indicated. Ranges include each numbered file.

- First, `review/editorial/abstract.txt` alone. I saved Section 1 before opening any other file.
- At repository level, `scripts/packets.json`, `rubrics/style_and_editorial.md`, `rubrics/verdict_calibration.md`, and `scripts/review_text.py`. I also read the shared `common.md`, `box.md` and `wallrich_academic_style_guide.md`.
- `review/editorial/manuscript.txt`, `review/editorial/supplement.txt`, `review/editorial/blueprint.md`, `review/editorial/blueprint_gate.md`, `manuscript/rendered/manuscript.pdf`, `manuscript/rendered/supplement.pdf`, `manuscript/rendered/manuscript_with_supplement.pdf`. Extracted text agreed page by page across the separate and combined PDFs. I checked the combined render visually and consulted original figure pages.
- `intake/paper.pdf`, `intake/claims.md`, `protocol/tier1_plan.md`, `protocol/checks.json`, `protocol/tier2_tickets.md`, `protocol/external_candidates.md`, `protocol/postlock_external_candidates.md`.
- `review/step4_code_audit.md`, `review/verdicts.md`, `review/judgements.json`, `review/reference_check.json`, `results/verdicts.json`, `results/concordance.json`, `results/prose_audit.json`, `results/tier1/T1-01.json` through `T1-08.json`, `results/tier2/T2-01.json` through `T2-04.json`.
- Selected sections of `analysis/01_anchor/{anchor.R,PATCHES.md,run.log}`, `analysis/02_recode/{02_tcga_analyses.R,RECODE_NOTES.md}`, `analysis/03_tier1/order.R`, `analysis/04_tier2/{tcga.R,ccle.R,concordance_causes.yaml}`, and `analysis/05_figures/figures.R`.
- The quotation verifier reads `review/editorial/round1_review.md`, the snapshots, `review/editorial/snapshot.json` and the two rendered HTML files for freshness checks.

## Main-Text Cut Nominations

### E20 — CUT · HARD · delete · manuscript.txt, §4.2

The substituted-score result is retrospective (T2-01), but the prose gives it the standing of the surrounding registered results. Remove the sentence. S14 already reports the comparison, and the registered nominal and adjusted counts independently establish the shortfall.
- Verbatim quote: "Substituting the independent gene-annotation reconstruction yields identical discovery counts (Supplement Section D)."

### E21 — CUT · SOFT · delete · manuscript.txt, §2

The access-log non-event interrupts the design account. Section E already describes scope, unsuccessful requests and the incomplete stage. Keep the planning contribution and its Section E pointer.
- Verbatim quote: "auditing its logged tool calls confirmed zero access to study data, code, or prior critiques (Supplement Section E)."

### E22 — CUT · SOFT · delete · manuscript.txt, §4.4

This repeats the mechanism findings immediately before the evidence for each. Move directly from the question to the multivariate test.
- Verbatim quote: "Our checks confirm the bulk ERV direction and a reduced tissue-adjusted cell-line IFN slope, while showing opposing within-group gene directions."

### E23 — CUT · SOFT · move_to_supplement · supplement.txt, Section D

Retain the processing detail with T2-03. The second mention in manuscript.txt §4.4 interrupts the transition from cell-line evidence to the missing patient-level check.
- Verbatim quote: "Exploratory diagnostics further show that CCLE expressed ERV counts depend on an unspecified expression cutoff while feature-row tie ordering shifts individual CCLE P values (Supplement Sections B and D)."

STATUS: ok
