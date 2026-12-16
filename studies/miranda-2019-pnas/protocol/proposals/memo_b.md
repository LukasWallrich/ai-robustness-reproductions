# Proposal memo: Miranda et al. (2019), PNAS 116(18):9020–9029

Scope note. No original analysis code was released (`dossier/code_static/SCREENING.md`), so every anchor below is the Methods-based clean-room recode (`anchor_mode: methods_recode`), and every comparison is with that rerun, not with the printed number. Page numbers are PDF pages of `intake/paper.pdf`. `intake/prior_knowledge.md` is present; none of the four entries (Zhang 2022, Madsen 2021, Baranovsky 2022, Yu 2023) informs any check below, so every proposed check is `outcome_blind`. The CPE purity, Liu clinical, Thorsson, Andor, Rooney, CIBERSORT and CCLE inputs are open; the three IHC cohorts (Fig. 3) and the scRNA-seq cell-type and patient crosswalk (Fig. 6B, Fig. S7) are author-supplied and absent from the release (`dossier/schema_summary.md`, "Unavailable source records"), which makes C1 and C4 `partial`.

## Part 1. Three-level threat scan (pre-narrowing)

Threats are grouped by level. Each gives the claim, the threat and its evidence. Items marked (check) are developed in Part 2.

### Level 1: data processing

1. **Undefined median survival for about half the cancers (C3a).** Fig. 1B's caption says grey points are cancers whose median overall survival "were not evaluable", yet the text prints n = 21 (p. 2) and plots "median survival rank". Cancers whose Kaplan–Meier median is not reached (likely including BRCA, PRAD, THCA, UCEC, KIRP, PCPG, TGCT, THYM and others, given Liu et al.'s short follow-up warning in `intake/codebook/Liu-TCGA-CDR_Notes.tsv`) must have been ranked by an undisclosed rule. With n = 21 and ρ = −0.60, the ranking rule for perhaps 8–12 tied or imputed cancers can move the estimate materially. (check)

2. **Clone-count variable and cohort (C2).** Andor et al. release three clone counts: EXPANDS (1,165 patients, 12 cancers, range 1–18), PyClone (1,107 patients, 1–12) and a purity-normalised count (1,157 patients, 1–19) (`dossier/schema_summary.md`, Andor source workbooks). The paper reports n = 935 across 11 cancers and never says which count it used or why one of the 12 Andor cancers is absent. The across-cancer ρ = 0.75 rests on 11 medians, so the choice of count and the dropped cancer are both consequential. Testable by cells on the recode, but it is an anchor-definition ambiguity for Step 3 rather than a separate check.

3. **Eligibility by consensus purity (C1–C4).** Patients "without a consensus purity score" were removed (p. 9); Aran's table has 220 missing CPE of 9,364 and only 21 cancer types, so this filter also defines the 21-cancer universe. Purity estimates fail more often in immune-rich or low-cellularity tumours, so the filter could trim the low-purity tail that most exposes the dilution confound (threat 11). With 2.3% removed this is unlikely to flip any claim; it is recorded as an anchor decision, not proposed as a check.

4. **Duplicate-specimen rule and SKCM metastases (C1–C3).** "Removed patients with duplicate samples" (p. 9) can mean dropping the participant or keeping one specimen; BRCA has 124 participants with multiple specimens, KIRC 77 (`dossier/schema_summary.md`, Expression matrices). SKCM is 368 metastatic to 103 primary specimens, and the paper itself shows metastases have higher stemness (Fig. 2C), so the within-SKCM association partly reflects sample-type composition. Both are unlikely to flip pattern claims across 21 cancers; recorded for the anchor.

5. **Gene-identifier and transcript collapsing (all claims; Axis A).** The paper used TCGAbiolinks legacy FPKM-UQ with "the transcript with the highest expression" per gene (p. 9); the released matrices are GENCODE v36 STAR gene-level FPKM-UQ with 60,660 Ensembl IDs mapping to 59,427 symbols. ssGSEA is rank-based, so this threatens the reproduced values rather than the direction of any claim. Untestable against the original pipeline; it belongs in `concordance_causes.yaml`.

6. **Thorsson ITH score floor and coverage (C2b).** The Intratumor Heterogeneity field is bounded 0–0.99 with 18.7% of 9,780 populated values exactly zero and skew 1.5; 1,300 of 11,080 participants have no value, and the caption says 20 cancers where the text says 21 (Fig. 4C vs p. 4). A Gaussian linear model on a floor-heavy bounded outcome is a vulnerable assumption shown by the schema. (check, with threat 9)

7. **ERV variance filter and scale (C4).** Thirty-three of the Rooney ERVs survived a filter "above the median interquartile range" (p. 9), and the RPM columns are extremely skewed (population skew up to 52, several with more than 10% zeros). Whether the redundancy analysis used raw or log2(x + 1) RPM is not stated for this step; Euclidean RDA on raw RPM is dominated by a handful of abundant ERVs. With n = 4,252 and P < 0.001 the permutation result is unlikely to flip, but the multivariate "pervasive" reading could depend on the scale. Not proposed; recorded for the anchor and as a possible stress cell.

### Level 2: analytical good practice

8. **Per-cancer immune–stemness correlations are unadjusted for purity (C1).** The headline Fig. 2B estimand is the raw within-cancer Spearman ρ; purity adjustment appears only in the pan-cancer and subtype linear models (pp. 3–4, 9) and in the SC4 null. The authors therefore exercised discretion about where purity enters. Because both the immune signature and CPE are functions of immune content, the adjusted and unadjusted analyses are each defensible and could diverge. (check)

9. **Gaussian linear models for a count and a floored score (C2b).** Clone count (1–18, 14% at the minimum) and the ITH score (threat 6) are modelled with ordinary least squares plus cancer-site fixed effects and purity (p. 4). A count likelihood or a censored-normal model is the standard alternative; the n = 935 clone-count result (P = 0.0002) is the one most exposed. (check)

10. **Inconsistent multiplicity handling for the "majority of cancers" count (C3b).** Fig. 2B, 5B, 6A and S4 use Benjamini–Hochberg thresholds, but the per-cancer Cox results are read at unadjusted P < 0.05 and the claim is a count of significant cancers (p. 2). Methods say BH "where appropriate" (p. 9). Eleven of 21 is the threshold implied by "majority"; a few borderline cancers would change the count. (check)

11. **Heterogeneous hazard ratios pooled by a common-effect stratified Cox (C3c).** The authors themselves report that the stemness log HR falls with median stemness (ρ = −0.59, p. 2), so the stratified pan-cancer coefficient 0.23 ± 0.03 averages heterogeneous effects with event-count weights. A random-effects summary with heterogeneity and a prediction interval would change the weighting, so it is a reported-beside diagnostic rather than a core check (folded into the Part 2 check on C3b as a diagnostic cell).

12. **Proportional-hazards violations inspected but not corrected (C3b).** Methods report cox.zph violations in "a few instances" attributed to long-term survivors (p. 9). A Cox coefficient under non-proportionality is a weighted average hazard ratio whose sign is stable in this situation, so this is unlikely to flip the within-cancer claim; recorded, not proposed.

13. **CCLE interferon model: tissue adjustment and haematopoietic exclusion applied separately, not jointly (C4, IFN leg).** The CCLE result is ρ = −0.22 overall, P < 0.001 with tissue of origin, and P = 0.02 when haematopoietic lines are omitted (p. 6). The two adjustments address the same lineage confound and were not combined; the omission model is already near threshold. DepMap annotation has 400 missing primary sites of 1,461 lines, so the tissue variable also requires a rule. (check)

14. **Redundancy-analysis term test (C4, ERV leg).** vegan tests terms sequentially or marginally; with stemness and immune signature both constraining, the order or type of test is a degree of freedom. With n = 4,252 and 1,000 permutations (floor 1/1001) the stemness term at P < 0.001 is unlikely to flip. Recorded as an anchor decision.

### Level 3: alignment of test and theory

15. **Dilution confound and the purity absence claim (C1, SC4).** The defence against immune-cell dilution is a non-significant pan-cancer purity–stemness slope (P = 0.23, p. 4). No SESOI for a purity–stemness association exists in the field, so the absence claim is untestable as an equivalence under the rubric; the consequence for C1 is instead tested directly by threat 8. The "anticancer immunity" construct is operationalised as inferred effector-cell abundance (xCell) and IHC T-cell counts; the construct limit is carried into the plan and is not repairable by modelling.

Further Level 3 notes, one line each. Compositional CIBERSORT fractions (p. 3) make "macrophage-dominated, CD8-depleted" partly arithmetic; testable but unlikely to flip a P < 10⁻¹⁵ result. Both ITH metrics are DNA-derived (Andor: exome-based EXPANDS/PyClone; Thorsson: ABSOLUTE-based), so the Discussion's "different data types (mRNA vs DNA)" (p. 7) overstates convergence; this is a wording issue, not a check. Subclone detectability rises with purity, which falls with immune infiltration, so some of the ITH association could be detection bias; the purity covariate addresses this only partly and the residual is untestable without re-calling clones. "Dramatically worse outcome" (p. 6) describes a pooled HR of about 1.26 per pan-cancer SD; this is an effect-size framing to report, not to test. The across-cancer immune–stemness null (P = 0.82, p. 4) is an absence claim without a defensible SESOI and is left untested. The "cell-intrinsic" ERV and IFN parts rest on CCLE (2 of 11 ERVs after tissue adjustment) and on restricted scRNA-seq data; the scRNA-seq leg is untestable from the release.

Leverage of single cancer types in the n = 11 and n = 21 across-cancer correlations (C2a, C3a, SC1) is a real small-sample concern. A leave-one-cancer-out stress test on each is cheap and is recommended to the cull as a `stress_test` cell attached to the across-cancer checks, but it never changes a label and is not one of the five proposals.

## Part 2. Proposed checks

All checks share the recode anchor: TCGA primary tumours (plus SKCM metastases) with a CPE value, one specimen per participant, stemness as ssGSEA (GSVA 2.6.15, `ssgsea.norm = FALSE`) of the 109-gene Dataset S1A list on log2(FPKM-UQ + 1), z-scored across the pooled TCGA set; immune signature as the sum of z-scored xCell 1.1.0 `rawEnrichmentAnalysis` scores for CD8+ T cells, NK cells and B cells; clinical endpoints from Liu et al. Seeds are fixed at 20191818 wherever a procedure is stochastic. Computing stemness and xCell scores once for the ~8,300 samples is the dominant cost (roughly one to two hours); each check below then runs in minutes.

### Check 1. Purity-partialled within-cancer association between stemness and immune signature

Claim and targets. C1, main estimand (Fig. 2B pattern; no numeric targets exist for the 21 per-cancer values). Related targets: `f2b_cap_immune_padj_threshold`, `p4_purity_stemness_p`.

Threat and evidence. Threats 8 and 15. The Fig. 2B correlations are raw Spearman ρ within each cancer; purity enters only the pan-cancer and subtype linear models (pp. 3–4) and the SC4 null (P = 0.23, p. 4). Immune infiltration dilutes cancer-cell transcripts, lowering the rank of stemness genes while raising the immune signature, so a negative within-cancer ρ can arise without any biology; conversely CPE is itself partly estimated from immune and stromal content (ESTIMATE, LUMP components of the Aran consensus), so adjusting for it removes part of the exposure of interest. Neither analysis is decisive, which is the definition of an equally defensible pair.

Single change. Replace the raw Spearman ρ within each cancer by the partial Spearman ρ given CPE purity: rank stemness, immune signature and CPE within the cancer, residualise the first two ranks on the third by least squares, and correlate the residuals. Everything else (sample, scores, BH across 21 cancers at 0.05) is unchanged.

Full effective specification. For each of the 21 cancer types: partial ρ as above; P from the t statistic with n − 3 degrees of freedom; 95% interval by Fisher z with standard error 1/√(n − 4). BH adjustment across the 21 P values. Leg estimate: the random-effects pooled Fisher-z correlation across the 21 cancers (metafor 5.2-1, `rma`, REML, back-transformed), computed identically on the anchor's 21 raw ρ and on the 21 partial ρ, so the pooling is a reporting device applied to both sides and the only change is the partialling. Heterogeneity (τ², I²) reported for both.

Cells compared. (a) anchor: raw ρ, 21 cancers, BH; (b) partial ρ given CPE, 21 cancers, BH. Supplementary cell (c): the paper's own pan-cancer linear model of immune signature on stemness with cancer-type fixed effects and CPE as main effect, reported beside, not label-driving.

Standing. `equally_defensible`. Adjusting for purity is standard practice in bulk-tumour immune analyses and the authors adopt it elsewhere in the same paper; not adjusting is defensible because CPE is partly a function of the outcome. Role `core`.

Estimand relation. `same_estimand`: same 21 populations, same within-cancer contrast between stemness and immune signature, same rank scale; purity is a nuisance term. If the lock team reads the conditional association as a different contrast, the check becomes `changed_estimand` and is reported beside the claim.

Rule and margin. Directional rule from `rubrics/verdict_calibration.md`, oriented so that negative association is positive: b = −(pooled partial ρ), interval from the random-effects model, δ = half the anchor's pooled |ρ| (descriptive benchmark from this sample; reported as "below half the estimate in this sample", never as "no meaningful effect"), w₀ = width of the anchor's pooled interval. The per-cancer count of significantly negative partial correlations after BH is reported alongside the anchor count as the pattern descriptor.

Gates and fallbacks. Gate: every cancer has n ≥ 30 and non-constant CPE; the random-effects model converges. Fallback, triggered only by a converged model failing the gate: if any cancer has n < 30, drop it from both cells and record the dropped cancer; if REML fails to converge, refit with the DerSimonian–Laird estimator in the same call. No fallback on an interruption.

Packages. GSVA 2.6.15, xCell 1.1.0, metafor 5.2-1, stats (`cor`, `lm`, `p.adjust`).

What a sceptic concludes. If b holds, dilution does not explain the within-cancer pattern and the authors' SC4 reasoning is corroborated directly. If the pooled partial association is below half the anchor or its interval includes zero, a sceptic concludes that much of the pervasive negative association is attributable to tumour composition and that C1 is weaker than printed. If it reverses sign, C1 is not supported as a within-cancer biological association.

Expected duration. Minutes after scoring.

### Check 2. Benjamini–Hochberg recount of cancers in which stemness is significantly prognostic

Claim and targets. C3 part (b), the "majority of cancers" count. Targets `p2_withincancer_cox_p_threshold`, `p2_withincancer_cox_n_favorable`, `f1c_cap_cox_ci_level`, `p9_cox_ci_level`.

Threat and evidence. Threat 10. The paper applies BH to every other 21-cancer volcano or bar plot (Figs. 2B, 5B, 5C, 6A, S4, S9) but reads the 21 per-cancer Cox models at unadjusted P < 0.05 and states the result as a count ("majority", "none", p. 2). Methods claim BH "where appropriate" (p. 9). This is an internal discretion affecting a claim that is literally a count of discoveries.

Single change. Apply BH across the 21 per-cancer Cox P values for stemness before counting.

Full effective specification. Per cancer: `coxph(Surv(OS.time, OS) ~ stemness + age + CPE)` from survival 3.8-13 with the Efron tie method, Wald P for stemness, 95% CI on the log HR; age from Liu's `age_at_initial_pathologic_diagnosis`; patients with missing OS, age or CPE dropped and counted. Anchor count k₀ = cancers with log HR > 0 and raw P < 0.05; check count b = cancers with log HR > 0 and BH-adjusted P < 0.05 across the 21 tests; in both cells also the number with log HR < 0 and (adjusted) P < 0.05. Diagnostic cell (label-neutral): random-effects meta-analysis of the 21 log HRs (metafor `rma`, REML) with τ², I² and the 95% prediction interval, reported beside the stratified pan-cancer coefficient as a description of heterogeneity (threat 11); it is `changed_estimand` because the weighting differs from the stratified Cox.

Cells compared. (a) anchor: unadjusted count; (b) BH-adjusted count; (c) diagnostic random-effects pooled log HR.

Standing. `equally_defensible`. Reporting 21 per-cancer intervals without adjustment is common in pan-cancer prognostic work; adjusting across 21 parallel tests that feed a single count claim is equally standard and is what the authors did for the parallel immune analyses. Role `core`.

Estimand relation. `same_estimand`: the per-cancer estimates and intervals are untouched; only the decision rule generating the printed count changes.

Rule and margin (judgement rule, locked). δ = 11 of 21, which is the smallest count that satisfies the paper's own word "majority" (p. 2); the margin is therefore paper-stated. `holds` if b ≥ 11 and no cancer is significantly protective after BH. `weakened_smaller` if 1 ≤ b ≤ 10 and no cancer is significantly protective (the prognostic direction survives where it is detectable but the majority wording does not). `does_not_hold` if any cancer is significantly protective after BH, since the claim also asserts "significantly positively prognostic for none". `indeterminate` if b = 0, because loss of significance alone is not evidence against direction. The anchor count k₀ is reported next to b.

Gates and fallbacks. Gate: each per-cancer model has at least 10 events and converges; cox.zph is run and its P values recorded but no model is altered (matching the paper, p. 9). Fallback, triggered by a converged fit failing the gate: a cancer with fewer than 10 events is retained in the count as non-significant and flagged. No fallback on interruption.

Packages. survival 3.8-13, metafor 5.2-1, stats `p.adjust`.

What a sceptic concludes. A count of 11 or more after BH confirms that the within-cancer prognostic pattern is not a product of unadjusted multiple testing. A count below 11 means the printed "majority" depended on the looser threshold the authors avoided elsewhere, and the claim should be restated as "in a minority of cancers, with none protective". A protective cancer surviving BH contradicts the "none" part directly.

Expected duration. Minutes.

### Check 3. Outcome-matched likelihoods for the within-cancer heterogeneity models

Claim and targets. C2 part (b), within-cancer linear models. Targets `p4_ith_andor_lm_p`, `f4b_cap_p`, `p4_ith_thorsson_lm_p`, `f4d_cap_p`, with `f4b_panel_rho` and `f4d_panel_rho` as reported pooled correlations.

Threat and evidence. Threats 6 and 9. The clone count is an integer 1–18 with 14% at the minimum and skew 1.15; the Thorsson ITH score is bounded 0–0.99 with 18.7% exact zeros (`dossier/schema_summary.md`). Both are fitted by Gaussian least squares with cancer-site fixed effects and purity (p. 4). Methods say residuals were inspected (p. 9) but report nothing; the schema shows the condition under which Gaussian inference is vulnerable, especially for the n = 935 clone-count model at P = 0.0002.

Single change. Replace the Gaussian likelihood by one matched to the outcome's support, keeping the linear predictor (stemness + cancer site + CPE) identical.

Full effective specification. Cell (a), clone count: negative-binomial GLM with log link (`MASS::glm.nb`, MASS 7.3-66), `clones ~ stemness + cancer_type + CPE`, Wald 95% interval for the stemness log rate ratio per pan-cancer SD. Cell (b), ITH score: left-censored normal (Tobit) at zero via `survival::survreg(Surv(ith, ith > 0, type = "left") ~ stemness + cancer_type + CPE, dist = "gaussian")`, coefficient per SD on the latent scale. The anchor cells are the OLS fits with the same formula. The Step 3 recode must settle whether purity is in the anchor (the text says yes, p. 4; the Fig. 4B/D captions say "controlling for cancer type" only); whichever the anchor adopts, the check keeps the same covariate set so that the likelihood is the only change. The clone-count variable (EXPANDS, PyClone or purity-normalised; threat 2) is likewise inherited from the anchor.

Cells compared. (a) OLS vs negative binomial for clone count; (b) OLS vs Tobit for ITH score. The leg takes the weaker of the two cell labels.

Standing. `equally_defensible`. Least squares with cancer fixed effects is consistent for the conditional mean of a count or a floored score and is common in this literature; a count or censored likelihood is the standard textbook alternative and is clearly better calibrated for inference at this skew and floor share. The argument for "clearly inferior" is incomplete at n = 935 and 6,791, so the standing stays equally defensible. Role `core`.

Estimand relation. `same_estimand`, argued as follows: the paper prints only direction and P values for these models (coefficients are not printed, p. 4, Fig. 4B/D), so the claimed quantity is the sign of the conditional association of heterogeneity with stemness within cancers; the sign is invariant to the link. The Tobit coefficient is on the same additive scale as OLS. If the lock team applies the scale rule strictly to the negative-binomial cell, that cell becomes `changed_estimand` and is reported beside C2.

Rule and margin. Directional rule, positive orientation. Cell (b): b = Tobit coefficient, δ = half the anchor OLS coefficient (descriptive), w₀ = anchor OLS interval width. Cell (a): b = negative-binomial log rate ratio; for comparability δ = half of (anchor OLS slope ÷ mean clone count), which is the first-order log-rate-ratio equivalent of the anchor slope, and w₀ = anchor interval width ÷ mean clone count; both conversions are stated as approximate descriptive benchmarks.

Gates and fallbacks. Gate: `glm.nb` converges with finite θ; `survreg` converges. Fallback on a converged fit failing the gate: if θ diverges (no overdispersion), fit a Poisson GLM with the same formula and record the switch; if `survreg` fails, use a two-part model (logistic for zero vs positive, OLS on positives) and record the switch. No fallback on interruption.

Packages. MASS 7.3-66, survival 3.8-13, stats `lm`.

What a sceptic concludes. If both cells hold, the within-cancer heterogeneity association is not an artefact of a mis-specified likelihood. If the clone-count interval under the negative binomial includes zero, the within-cancer clonality leg of C2 is fragile and the "both across and within cancers" sentence (p. 4) rests on the Thorsson score alone. If the Tobit interval includes zero at n = 6,791, a sceptic would doubt the printed P < 10⁻¹⁵ reflects more than floor-driven leverage.

Expected duration. Minutes.

### Check 4. CCLE interferon association with tissue of origin and haematopoietic exclusion applied together

Claim and targets. C4, IFN leg, CCLE part. Targets `p6_ccle_ifn_rho`, `p6_ccle_ifn_p`, `p6_ccle_ifn_tissue_p`, `p6_ccle_ifn_nonheme_p`, `s11a_panel_ccle_ifn_rho`, `s11a_panel_ccle_ifn_p`, `s11a_cap_ccle_ifn_p`, `s11a_cap_ccle_tissue_n_threshold`, `p5_ccle_n_lines`.

Threat and evidence. Threat 13. The cell-intrinsic IFN claim is the only C4 leg whose evidence is both open and inferentially close to threshold: ρ = −0.22 across 1,048 lines, P < 0.001 with tissue of origin, but P = 0.02 when haematopoietic lines are omitted (p. 6). Haematopoietic lines carry high IFN pathway expression and low epithelial stemness, so they can generate the overall correlation by between-lineage contrast; the tissue fixed effect handles between-lineage means but keeps the haematopoietic lines, while the exclusion model drops them but, as written, has no tissue term. The conjunction the Discussion implies ("cell-intrinsic", p. 8) is the model with both.

Single change. Add the tissue-of-origin main effect to the paper's non-haematopoietic linear model (equivalently, drop haematopoietic lines from the tissue-adjusted model).

Full effective specification. Stemness and reactome IFN α/β ssGSEA computed on log2(RPKM + 1) of the CCLE GCT (56,318 features × 1,048 lines) with GSVA 2.6.15 `ssgsea.norm = FALSE`, z-scored within CCLE. Tissue = `Site_Primary` from `Cell_lines_annotations_20181226.txt`; lines with missing site are dropped and counted; tissues with 10 or fewer lines are dropped as in the S11A caption, applied identically to anchor and check cells. Haematopoietic = the haematopoietic and lymphoid tissue level of `Site_Primary` (the exact level string is taken from the annotation file at run time and recorded). Model: `lm(ifn ~ stemness + tissue)` on non-haematopoietic lines; stemness slope per SD with model-based 95% interval. Secondary cell: the same with tissue as a random intercept (lme4 2.1-0 `lmer`, REML, Wald interval), to show the result does not depend on fixed versus random handling of about 20 tissue groups.

Cells compared. Anchor cells reproducing the paper: (i) Spearman overall; (ii) `lm(ifn ~ stemness + tissue)` on all lines; (iii) `lm(ifn ~ stemness)` on non-haematopoietic lines. Check cells: (iv) `lm(ifn ~ stemness + tissue)` on non-haematopoietic lines (core); (v) random-intercept variant (reported beside).

Standing. `equally_defensible`. Each adjustment is one the authors themselves chose; applying both is a natural, not uniquely correct, specification (one could argue the tissue term over-adjusts if stemness differs systematically by lineage for biological reasons). Role `core` for the IFN leg of C4.

Estimand relation. `same_estimand` relative to the paper's own non-haematopoietic model (iii): same population (non-haematopoietic lines), same slope of IFN score on stemness per SD; tissue is a nuisance term.

Rule and margin. Directional rule, oriented so that a negative slope is positive: b = −slope from cell (iv), δ = half the anchor's tissue-adjusted slope magnitude from cell (ii) (descriptive), w₀ = width of cell (ii)'s interval.

Gates and fallbacks. Gate: at least 500 lines and at least 8 tissues remain after the filters; the fixed-effects model is full rank. Fallback on a completed fit failing the gate: relax the tissue-size filter to more than 5 lines and record the change. No fallback on interruption.

Packages. GSVA 2.6.15, lme4 2.1-0, stats `lm`.

What a sceptic concludes. If the joint model holds, the cell-intrinsic IFN association survives the lineage confound and C4's IFN leg stands on open data. If the interval includes zero, a sceptic concludes that the CCLE IFN evidence is driven by haematopoietic versus solid-tumour contrast and that the cell-intrinsic claim rests on the restricted scRNA-seq data and the non-neoplastic GSE30652 analysis alone.

Expected duration. About 15 minutes including CCLE ssGSEA.

### Check 5. Across-cancer survival correlation under defined summaries of survival

Claim and targets. C3 part (a). Targets `p2_surv_across_rho`, `p2_surv_across_p`, `p2_surv_across_n`, `f1b_panel_surv_across_rho`, `f1b_cap_surv_across_p`.

Threat and evidence. Threat 1. Fig. 1B ranks "median survival" for 21 cancers while its caption admits that some medians "were not evaluable" (p. 2). A Kaplan–Meier median is undefined when survival stays above 0.5 at the end of follow-up, which with TCGA follow-up applies to a large share of the 21 cancers (`intake/codebook/Liu-TCGA-CDR_Notes.tsv` warns of short follow-up). An n = 21 Spearman with roughly half its y-values assigned by an undisclosed rule is a discretionary data-processing step with direct leverage on ρ = −0.60.

Single change. Replace the undefined median by a survival summary that is defined for every cancer, keeping the unit (cancer type), the stemness summary (median z-scored stemness) and the Spearman statistic unchanged.

Full effective specification. Per cancer, Kaplan–Meier fit of OS from Liu et al. on the eligible cohort (`survfit`, survival 3.8-13). Anchor cell (a): KM median; cancers whose median is not reached are assigned a value above the largest estimated median, tied among themselves, so that n = 21 (this is the only rule consistent with the printed n and the grey points placed within the ranking in Fig. 1B; the recode records it as an anchor decision). Check cells, all with n = 21 and Spearman ρ with 95% Fisher-z interval and the t-approximation P: (b) 5-year restricted mean survival time from the same KM curve (the restricted mean reported by `summary(survfit_object, rmean = 1826)$table`); (c) KM survival probability at 5 years; (d) 10-year restricted mean survival time. Supplementary cell (e): KM medians with the non-evaluable cancers excluded, n < 21, reported beside as `changed_estimand` because the population changes.

Cells compared. (a) anchor vs (b), (c), (d) as a targeted multiverse of three equally defensible, fully defined summaries; the core leg takes the weakest label among (b)–(d). Cell (e) reported beside.

Standing. `equally_defensible`. When medians are not reached, restricted mean survival or a fixed-horizon probability is the standard defined alternative; ranking non-evaluable medians as longest is also a coherent reading of the figure. Role `core`.

Estimand relation. `same_estimand`, argued: the claim's estimand is the rank association between cancer-level stemness and cancer-level survival across the same 21 cancers, and Spearman uses only the ordering of cancers; cells (b)–(d) are alternative, fully defined orderings of the same survival curves. If the lock team reads the change of survival summary as a change of scale, cells (b)–(d) become `changed_estimand` and are reported beside the claim, leaving C3a with only the anchor and cell (e).

Rule and margin. Directional rule, oriented so that negative ρ is positive: b = −ρ per cell, Fisher-z interval with n = 21, δ = half the anchor |ρ| (descriptive), w₀ = anchor interval width. A leave-one-cancer-out sweep over the 21 cancers is attached to each cell as a `stress_test` (range of ρ reported, never label-driving).

Gates and fallbacks. Gate: every cancer has at least 20 patients with non-missing OS and at least 5 deaths, and follow-up reaches 5 years in every cancer for cells (b)–(c). Fallback on a completed fit failing the gate: if a cancer's maximum follow-up is below 5 years, set the horizon for (b) and (c) to the smallest maximum follow-up across cancers and record the horizon. No fallback on interruption.

Packages. survival 3.8-13, stats `cor.test`.

What a sceptic concludes. If all three defined summaries hold, the across-cancer survival gradient does not depend on how undefined medians were ranked. If any cell's interval includes zero or falls below half the anchor, a sceptic concludes the printed ρ = −0.60 is partly an artefact of the ranking rule for non-evaluable cancers and that the across-cancer survival claim should be stated as fragile. Sign reversal would mean the across-cancer claim is not supported.

Expected duration. Minutes.

## What the released data cannot test

The three IHC cohorts (colorectal n = 33, lung n = 35, ovarian 44 samples from 12 patients) and their mixed models are author-supplied and absent, so the C1 corroboration in Fig. 3 and every `p4_crc_*`, `p4_lung_*`, `p4_ov_*` and `f3*` target are `restricted_data`; the ovarian dependence structure in particular cannot be examined. The scRNA-seq per-patient IFN correlations (Fig. 6B, targets `f6b_*`, `p6_sc_*`) and the cell-type stemness comparison (Fig. S7) depend on an unavailable cell-type and patient crosswalk. The two absence claims that underpin C1's interpretation (purity–stemness P = 0.23; across-cancer immune–stemness P = 0.82) have no informed SESOI and are left untested as absence claims; Check 1 tests their consequence for C1 instead. The construct gap between inferred effector-cell abundance and "anticancer immunity", and between an expression signature and cancer stem cells (authors' caveat, p. 9), is carried into every claim's scope sentence and is not a modelling question. Detection bias in clone calling as a function of purity (Level 3 note) would need re-called clones and is unresolved. Gene-identifier differences between the legacy and current GDC pipelines (threat 5) affect Axis A agreement and cannot be resolved against the original run.

STATUS: ok
