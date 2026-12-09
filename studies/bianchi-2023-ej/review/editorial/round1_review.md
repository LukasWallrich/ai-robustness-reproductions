# Round 1 editorial review

## 1. Abstract-only assessment

The comparison is between non-capital Italian municipalities near and far from wartime bombing targets after the 1993 property tax reform. The abstract leaves the reader to infer why distance distinguishes exposure to the fiscal reform. It describes a translation of the original scripts, an independent recode, and registered checks using open municipal files. It explicitly exempts the social-security microdata, but does not identify which headline results depend on them.

The consequential update is the difference between recalculating published estimates and testing their sensitivity. Female headcount estimates remain positive, but the interval for 2011 employment includes zero when inference follows the assignment groups. Some municipal childcare measures hold up better, although facility counts and enrolment depend on the specification. A direct comparison supports larger gains in municipalities with more young parents. The abstract also reports a political-competition gradient while noting sparse support at the upper end. These are municipal comparisons. How much of the estimated change in employment occurred among mothers because of expanded childcare remains uncertain. The closing sentence runs a discrepancy in two printed standard errors together with this broader uncertainty, making it hard to tell which evidence motivates the policy conclusion.

## 2. What the registered evidence supports

| Focal claim | Strongest supported conclusion | Comparison with the manuscript |
|---|---|---|
| Municipal nursery provision and enrolment | Target-adjacent municipalities generally have more nursery provision after 1993, and the enrolment contrast is positive in the original model. Four of five core checks retain the required positive pattern for the outcomes they test. Within provinces, spending and public-facility differences become small and uncertain. Separately, baseline-by-year controls reduce the estimated gain to 1.20 pupils [0.05, 2.35] and both share estimates approach zero. | The title generalises trend sensitivity beyond enrolment. The abstract and §4.2 give both the confirmation and attenuation. The Discussion overstates the province-year result. Provision is a post-only cross-sectional comparison. |
| Aggregate female labour supply and the employment gap | All tested point estimates retain the predicted sign. Four of five outcomes still exclude zero at 90% with assignment-group clustering, including both labour-force counts. Every core check leaves at least one required result uncertain. Within matched pairs all four female headcount intervals include zero, while the estimated gap narrowing remains 16.00 [4.98, 27.02]. | The title and abstract frame the change as loss of precision. §4.1 and Figure 1 show that some estimated gains also shrink. The Discussion captures the conjunction but risks obscuring the estimates that remain distinguishable from zero. No equivalence or male-null result was established. |
| Young-parent municipalities | The top-quartile-minus-other labour-force contrast is positive in both 2001 and 2011, including under assignment-group clustering. The 2011 difference is 87.86 women [24.63, 151.09] at 90%. The within-top-quartile gain of 88.37 corresponds to 16.3% of that subgroup's pre-reform mean. | The title can reasonably centre the aggregate result. §4.3 and the Discussion report the confirmation. The abstract and Table 2 blur two contrasts. The grouping is a municipal characteristic and the outcome is a headcount of women. |
| Age-specific entry and reservation wages | The public deposit cannot evaluate the age-specific private-sector entry, re-entry and wage pattern. The original authors interpreted realised wages and work patterns as evidence about reservation wages. The public municipal regressions cannot identify a childcare-mediated effect on mothers. | The claims in the original are identifiable in §1. The title makes no age-specific claim. §4.5 and the Discussion acknowledge the restriction. The abstract leaves the link between exemption and mechanism implicit and places the SE discrepancy next to the policy inference. |
| Political competition | Female headcount effects are larger where post-reform mayors serve fewer terms. All four direct per-term labour contrasts exclude zero at 90%, including with assignment-group clustering. In 2011 the labour-force contrast is 141.43 women [44.46, 238.39]. Support near two terms is sparse. Estimated nursery-pupil interaction intervals include zero and the social-spending runoff result is specification-sensitive. | The title does not need a second moderation headline. §4.4 and the Discussion acknowledge the labour confirmation. The abstract leaves the outcome of the slope unclear. The original authors already characterised this heterogeneity as suggestive. |

Intervals in this table for nursery outcomes are 95%; labour outcomes are 90%. The evidence comes from `protocol/tier1_plan.md`, the corresponding `results/tier1/` cells and `results/verdicts.json`.

## 3. Findings for revision

### E01 — HARD — Abstract and manuscript §1 · Exposure and comparison

The introduction assigns the mistaken strikes to the target towns. In the original article (pp. 1739, 1748–1752 and Table 5 note), the towns were designated targets. Their neighbours were more liable to accidental strikes, had newer buildings on average and thus a larger property-tax base. Controls neighboured matched non-target towns. The abstract omits the housing-age link. Identify the two municipal groups and the proxy for differential fiscal exposure without implying measured bombing or a tax effect per euro.

- Verbatim quote: "municipalities adjacent to towns mistakenly struck by post-armistice Allied bombings"

### E02 — HARD — Abstract and Supplement A Table 4 · Source and strength of original claims

The original abstract (p. 1738) names services, political competition in service provision, female labour supply and the employment gap, and offers nursery provision as a probable mechanism. The young-parent result is in §3.2 (p. 1761), political moderation of labour in §3.5 (p. 1765), and the interpretation of age-specific entry and realised wages in §3.6 (pp. 1766–1769) and the conclusion. Reservation wages were inferred. Table 4 supplies paraphrases and single-page locations where Methods promises a verbatim ledger. Use the source passages in `intake/claims.md` to distinguish what the authors observed, inferred and qualified.

- Verbatim quote: "Their abstract and results conclude that decentralisation expanded nurseries, raised female labour supply, narrowed the gender employment gap, concentrated gains among young parents and competitive municipalities, and lowered young women’s reservation wages."

### E03 — HARD — Title, abstract, manuscript §§4.1–5 and Figure 2 · What changed

This compresses two different changes into a loss of precision. In `results/tier1/T1-04.json`, `cells.emp_2001` falls from 13.21 to 5.26 while its 90% interval width barely changes (17.92 to 18.17). Assignment clustering changes uncertainty alone. Province-year effects preserve positive 90% intervals for all four female headcounts while the gap estimate falls. No core check supports the whole prespecified pattern. In the title, baseline-trend sensitivity also applies to enrolment only. In Figure 2 and its interpretation, the three provision outcomes are adjusted post-only differences, with no observed pre-reform change. Make the headlines distinguish attenuation, uncertainty and the outcomes actually measured.

- Verbatim quote: "Aggregate female labour-supply estimates stay positive yet lose precision across every core check"

### E04 — HARD — Manuscript §5 · Nursery spending and facilities

The estimates shrink to 0.045 percentage points [−0.082, 0.172] and 0.005 facilities [−0.027, 0.036]. Both upper limits still exceed half their original estimates. `results/verdicts.json`, `checks.T1-03-C1.cells`, classifies both as `weakened_uncertain`. Describe what these intervals permit, including modest positive differences.

- Verbatim quote: "nursery spending share and public facility counts disappear under province-by-year fixed effects"

### E05 — HARD — Abstract, manuscript Table 2 and §4.3 · Subgroup contrasts and denominators

`T1-07.json`, `reported.top4_2011.municipality`, gives the difference between subgroup effects as 87.86 women and the within-top-quartile effect as 88.37. The latter divided by 541.227 is 16.3%. Table 2 puts the two estimates in one row labelled as the top quartile. Identify the two numerators and the population in each contrast. `T2-03.json`, `results.subgroup_percent`, reconstructs the published 12.9% and 19.6% using rounded counts, while full precision gives 13.0% and 19.7%. A reconstruction establishes arithmetic compatibility only.

- Verbatim quote: "87.86, 90% CI [24.63, 151.09]; 16.3% over the subgroup baseline"

### E06 — HARD — Abstract, manuscript §§3 and 4.5 · Public concordance and restricted verification

Standard errors are distinct from point estimates. `results/concordance.json`, `summary.paper_vs_anchor` and `values.txt_p25_shareempwomen_2001_pp`, show 14 computable targets outside printed precision, including an employment-rate change (0.74 printed versus 0.662). The childcare mechanism remains uncertain because of identification and restricted access, independently of the two nursery SEs. Tie the exemption explicitly to the age-specific entry, re-entry and wage evidence. The original p. 1738 records that the journal itself obtained temporary access and checked the restricted code. Table 1D contains descriptive statistics, while Figure 5 contains regressions. Distinguish this team's access from the journal's verification and limit the open-coverage claim to targeted analyses (`analysis/01_anchor/PATCHES.md`, scope). The restricted pre-trend evidence in the original Figure 4 also falls outside the public reproduction.

- Verbatim quote: "Public point estimates reproduce except two printed nursery-pupil standard errors differing from the deposited workbook, leaving childcare-driven maternal employment less certain for decentralisation policy."

### E07 — HARD — Manuscript §2, §4.1–4.2 and Table 2 · Analysis samples and references

The same release and eligibility rules can yield different fitted rows. `T1-02.json`, `fits`, has 28,430 presence rows originally and 28,411 with census controls. `T1-03.json` has 17,326 versus 17,194 facility rows. Single-arm province-years measure support, not the sample-loss contribution to the estimate. `T1-06.json`, `reported.public_nursery_removed`, records 685 all-zero rows removed by Poisson. `T1-05.json` specifically refits each original on common rows. For its three highlighted Table 2 rows, the corresponding anchors are 2.4654 [1.2049, 3.7259], 1.1228 [0.1785, 2.0670], and 0.04089 [0.02447, 0.05732]. Table 2 instead uses the full-sample originals. Identify which comparison each column and Figure 2 benchmark represents, and distinguish observed loss of rows from any inferred explanation of the coefficient change.

- Verbatim quote: "each check compares an alternative model against the rerun original model on the same data"

### E08 — HARD — Manuscript §§4.1 and 5, Supplement C · Spatial dependence

`T1-04.json`, `reported.lf.pair_cluster`, combines pair-year effects with pair clustering. The Conley intervals in `T1-01.json`, `reported.lf.conley_*`, use the original region-year fit. The highlighted 50 and 250 km intervals include zero, as does 100 km, but the registered 1,000 km interval for 2011 labour force is [1.96, 43.60]. Report the models actually estimated and the bandwidth-sensitive result. A combined pair-year/Conley result is unsupported.

- Verbatim quote: "combining matched-pair-by-year effects with pair clustering or Conley spatial standard errors widens intervals further."

### E09 — HARD — Manuscript §4.1 · Leverage diagnostic

`T1-06.json`, `reported.lf_leverage` and `emp_leverage`, and `analysis/03_tier1/counts_trends.R` identify the trimmed fits as linear levels models. The Poisson alternatives were fitted on their own eligible samples. Limit the top-1% conclusion to the scale examined.

- Verbatim quote: "so neither scale is driven purely by extreme outliers"

### E10 — HARD — Manuscript §3, Supplement B and D · What the recode diagnostics explain

`T2-01.json`, `results.t5_hasnursery_ry`, compares 0.05417 in 28,430 rows with 0.00860 in 28,464. Panel B adds baseline-by-year controls, but panel C replaces the administrative/geographic regressors with baseline-by-year controls. The latter is more than toggling three terms. `T2-02.json` verifies a combined subgroup coding change. `T2-03.json` leaves several article-versus-code text summaries unresolved. Separate verified implementation differences from unidentified reporting decisions, specify the covered coefficient families and explain the extra employment model behind the recode's 101 versus 100 computable targets. The 15 cross-implementation matches use numerical tolerances in the verdict rubric, so “exact machine matches” overstates identity. Clarify that 90% is the registered level for the subgroup test requested by `lincomest`, whereas the plotting call in the A4 script uses default 95% bounds. The appendix graphic itself was unavailable.

- Verbatim quote: "Refitting those exact choices reconciled every divergent coefficient."

### E11 — HARD — Manuscript §2 and Supplement C Table 9 · Missing companion intervals and reported checks

Table 9 displays one level per comparison. `protocol/checks.json`, `conventions.other_level_reported`, and each check's `reported.other_interval_levels` specify the companion level. For 2011 employment, assignment clustering gives 90% [−0.15, 36.30] and 95% [−3.65, 39.80]; even the original 95% interval includes zero. Several registered secondary quantities are also hard to recover from C, e.g. the separate gap years, the four Conley bandwidths, and the original 0/3-term conditional effects. Supply or precisely locate the saved comparison panels, label their intervals and status, and make the file-drawer claim about complete reporting accurate.

- Verbatim quote: "companion levels appear in Supplement Section C"

### E12 — HARD — Supplement A and C Table 9, manuscript §5 · Reconstructing decisions

The six claim rules give the correct five ratings. At the cell level, though, Table 9 rounds the trend-check population-share upper limit and half-anchor to an apparent tie (0.02). Saved values are 0.0190225 and 0.0204471, giving `does_not_hold` (`T1-05.json`, `cells.share_pop`, and `verdicts.json`, matching cell). The gap's width ratio of 1.60 explains the trend-continuation leg's `indeterminate`. The one-versus-two-term test has identical contrasts by construction and a special nonpositive-anchor rule in `protocol/tier1_plan.md`, T1-09. Provide enough precision, thresholds and leg decisions to recover the labels. State that the half-anchor benchmark is treated as fixed, with no interval for the difference from it. “Half-sample benchmark” in §5 suggests subsampling. Supplement C also needs to point readers to the distinct percentage transformation, 100 × (exp(b) − 1), behind 10.4% proportional growth, as opposed to the headcount mapping.

- Verbatim quote: "Every check leg combines its required cells by weakest-cell conjunction."

### E13 — HARD — Supplement B–D · Exact model and transformation definitions

Table 7 maps commands, but the reader cannot reconstruct several consequential contrasts from B–D. For A9 the four nuisance terms retained in both fits are specified in `protocol/tier1_plan.md` and `review/step4_code_audit.md` §2. For A4, distinguish the author coding (non-capital reference population, type-2 quantile, strict upper cut, missing coded zero) and the recode (matched population including capitals at cutpoint construction, type 7, ≥, missing excluded; `analysis/04_tier2/run.R`, `T2-02.json`). For the Poisson mapping, Table 5 states the formula, but the treated means used to scale estimates and endpoints are only in `T1-06.json`, `reported.*.treated_anchor_mean` (e.g. 17.5894 for pupils). Identify the needed specifications and inputs at their point of use. `review/reference_check.json`, `correia2020`, verifies a PPML paper, not the source for the linear reghdfe CR1 convention. Cite the actual mapping evidence in `analysis/01_anchor/PATCHES.md`.

- Verbatim quote: "Table 7 documents the estimator and finite-sample degrees-of-freedom mappings matching period Stata reghdfe (Correia et al., 2020)."

### E14 — HARD — Manuscript §2/Table 1 and Supplement C · Assignment groups and sample-dependent diagnostics

`T1-01.json`, `reported.tax.seed.groups` and `transfers.seed.groups`, both give 590, versus 593 for the focal labour fits. The expression for `seed_id` is also displayed as a product, which taken literally pools all controls. The operational cluster is the ordered pair (matched-pair ID, treatment arm), encoded as twice the pair ID plus the arm (`analysis/03_tier1/data.R`). Report the relevant sample for counts, distinguish municipalities from municipality-year rows, and specify grouping unambiguously. Similarly `T1-02.json`, `cells.*.gate.merge_loss_share`, spans 0.067%–0.069%; the single 0.067% in C does not describe all three fits.

- Verbatim quote: "yielding 593 clusters across all fitted samples"

### E15 — HARD — Manuscript §2 and §5, Supplement E · Provenance of the two prior-informed checks

Table 1 names only the separate trend check in this disclosure. `protocol/checks.json`, `checks[T1-01,T1-05].blinding`, and Supplement E identify the other as assignment-group clustering, a core correction that contributes to both nursery and aggregate labour ratings. Seven checks are `outcome_blind` under the plan despite the internal planners' access to prior work. Identify the two in main Methods and explain their different roles. The external paper-only review supplied ten pre-lock candidates and zero PX candidates, as E correctly states.

- Verbatim quote: "The sensitivity check adding baseline-by-year trends to census nursery regressions was informed by a prior public audit (Chavez, 2026) and registered separately so it never alters formal ratings."

### E16 — HARD — Manuscript §4.2 and Supplement C · What the nursery cross-tab establishes

`T1-02.json`, `reported.nursery_agreement`, establishes discordance between recorded fields. It cannot identify whether the indicator includes private facilities, records a different construct, or contains reporting error. There are 7,775 positive-presence/zero-count rows and 82 negative-presence/positive-count rows. The quoted 11,332 missing counts are among rows with known presence; another 143 lack both fields, giving 11,475 missing counts overall. State the denominator and bound the interpretation to the observed disagreement.

- Verbatim quote: "Thus, the presence indicator does not capture public nursery buildings alone."

### E17 — SOFT — Manuscript §4.3, Supplement C · Multiplicity

`T1-07.json`, `reported.family`, gives .085 for both years. That is below .10 and above .05. At a familywise .10, Bonferroni intervals cross zero for the top quartile while Holm rejects. Give the criterion alongside each adjustment, preserve the registered unadjusted 90% result, and remove the duplicated equality marker.

- Verbatim quote: "the top-quartile Holm-adjusted p-value is = .085"

### E18 — HARD — Manuscript §4.4 and abstract · Moderation scope

`T1-09.json`, `reported.lf_support`, includes both one and two terms in both arms. Only seven of 2,260 municipalities reach at least two. The one-to-two contrast is within observed support and algebraically equals the original per-term slope. It depends on linearity and has sparse observations near two. The post-reform moderator limits causal attribution. Specify that the confirmed slopes concern labour headcounts. Neither nursery-pupil service interaction excludes zero, and the service component lacks a registered label.

- Verbatim quote: "so the contrast extrapolates a linear slope fitted mainly over 1.0 to 1.8."

### E19 — SOFT — Supplement A Table 6 · Missing alternative for the transformation choice

The alternative column is an em dash for B7 although `review/verdicts.md`, Axis B, names the Poisson log coefficient as the proposed proportional-effect measure. Put the alternative alongside that choice. The same Poisson fit also informs B6, which addresses a different question; the ten choice positions should still be counted once each.

- Verbatim quote: "Inverse hyperbolic sine of a count with zeros read as log points"

### E20 — HARD — Manuscript §5.1 and Statements, Supplement F · Responsibility and timing

Supplement F gives model-specific CRediT bindings, including future revision, final gate and cold replay roles. The Step 6A snapshot cannot establish that a later replay or editorial gate has happened. Some roles share a model family. Report assignments and completed contributions accurately, preserve the human-only sign-off fields allowed by rubric A11, and describe human oversight as pending until attested. Social Impact covers both the policy question and reputational risks of the reproduction, but its general claims about lowering verification costs and what standard peer review often misses have no comparison in the study.

- Verbatim quote: "Separate models handled planning, original-code translation, clean-room recoding, robustness execution, code and verdict auditing, drafting, accuracy and editorial review, and cold replay."

### E21 — SOFT — Manuscript §3 · Scope of the author-code assessment

The assessment names real issues and distinguishes them from third-party software. `analysis/01_anchor/PATCHES.md`, “Substantive code-correctness assessment”, also verifies the sample indicators, exclusions, periods, treatment terms and clustering, and notes that several scored variables arrived preconstructed. Give the positive findings and the upstream boundary so readers can distinguish a faithfully implemented model using flawed inputs from a coding error that changes a fit. Figure A6 duplicate absorbs, for example, are not evidence of a changed coefficient.

- Verbatim quote: "Third, auditing the deposited scripts revealed substantive author-code issues preserved in the translation"

### E22 — SOFT — Manuscript Table 1 · Registered methods for a general reader

Table 1 uses internal IDs for check names and reproduces specification strings, including the pre-trend formula, that are already in Supplement A. Most rows label the threat but leave the reader to infer its substantive justification. Give each check a recognisable name, the design reason and its role so the main table can be used to interpret the results. Retain the full operational details in the supplement.

- Verbatim quote: "cluster by seed_id (pro_com_bombed_layer_match x layer1_matched_bomb) instead of pro_com; point estimates unchanged"

## 4. Cross-checks and coverage

- **Numbers and exhibits.** I compared all 56 rows in Supplement C Table 9 with the estimates, interval endpoints, route and labels from the nine saved checks. They agree at the displayed precision. The two rendered headline figures (manuscript PDF pp. 5 and 7) show the expected outcomes, directions, confidence levels and unestimated combinations. The negative male-minus-female gap is sign-reversed for the plotted post-reform average. E07 and E11 explain why the baseline used in a given comparison and the precision of its display still matter.
- **Verdicts.** All 56 labelled cells passed their primary gates. The infeasible interpolation diagnostic leaves the 1991-control comparison eligible. The width-based `indeterminate` label for the pre-trend-adjusted gap in T1-08 reflects an estimated interval, not a failed fit. Nursery expansion and aggregate labour are Qualified under priority 5. The former has one uncertain core leg and the latter has four uncertain legs and one indeterminate, equally defensible leg. The young-parent and political-labour claims also reach priority 5 because unresolved threats remain despite their successful direct tests. The restricted age claim is Untested under priority 1. The separate T1-05 leg and the retrospective tickets do not change those ratings. There is one decision per contested choice, including the B2 change from Inferior to Error on the registered data-quality condition.
- **Translation, scope and concordance.** The translated and partial designations agree across the plan, audit, results and Methods. There is no claim of native Stata execution in this reproduction. The journal's own earlier check is distinct. The translated run has 86 printed-precision matches, five minor deviations and nine material discrepancies among 100 computable targets, with zero MCSE-only agreements. Eleven of the 112 targets require restricted data and one lacks a corresponding released analysis. The two printed pupils SEs are 0.746 and 0.775 versus 0.637 and 0.766 in the workbook and translation. Their publication history remains unresolved. Confirmation of an arithmetic reconstruction in a retrospective ticket does not identify the original authors' undocumented process.
- **Code reliance.** This model family wrote the analysis. I rely on `review/step4_code_audit.md` (Step 4B) for its correctness, estimator mapping, sample logic and execution. I checked the reporting against the saved evidence, including places where a generalisation in prose or in the audit was broader than the saved field. No model rerun or revised verdict is needed for these findings.
- **Fairness, references and focus.** The source is the journal PDF. The journal page equals the PDF page plus 1737. The manuscript names the original authors' limits on mechanisms and suggestive political heterogeneity. Supplement E correctly distinguishes seven outcome-blind and two prior-informed registered checks, the partial external review, and zero post-lock candidates. All thirteen distinct bibliography keys across the two snapshots have a verification entry in `review/reference_check.json`. The one prior essay has a URL and no DOI. Bibliographic verification does not establish that a reference supports a particular estimator claim (E12). Both social-impact topics and the model-by-role table are present. Human attestations are explicitly reserved for sign-off. `results/prose_audit.json` records no hard failures or soft findings, 4,737 rendered main-text words, mean sentence length 22.7 and ten multi-parenthetical sentences. It does not test the scientific discrepancies above.

## Files opened

Section 1 was saved immediately after reading `review/editorial/abstract.txt`, before opening any other file. Study paths below are relative to `studies/bianchi-2023-ej/`. Braces enumerate filenames in the same directory.

- Snapshots and packet manifest: `review/editorial/{abstract.txt,manuscript.txt,supplement.txt}`, `provenance/packets/6A.json`. Rendered PDFs: `manuscript/rendered/{manuscript.pdf,supplement.pdf,manuscript_with_supplement.pdf}`.
- Original and registration: `intake/{paper.pdf,claims.md}`, `protocol/{tier1_plan.md,checks.json,tier2_tickets.md,external_candidates.md,postlock_external_candidates.md}`.
- Audit and results: `review/{step4_code_audit.md,verdicts.md,judgements.json,reference_check.json}`, `results/{verdicts.json,concordance.json,prose_audit.json}`, `results/tier1/{T1-01,T1-02,T1-03,T1-04,T1-05,T1-06,T1-07,T1-08,T1-09}.json`, `results/tier2/{T2-01,T2-02,T2-03}.json`.
- Packet analysis files: `analysis/run.sh`, `analysis/01_anchor/{PATCHES.md,anchor.R,export.R,run.log,run.sh,stata.R}`, `analysis/02_recode/{RECODE_NOTES.md,recode.R,run.sh}`, `analysis/03_tier1/{PERFORMANCE.md,controls.R,counts_trends.R,data.R,geography.R,models.R,moderation.R,run.R}`, `analysis/04_tier2/{concordance_causes.yaml,run.R,workbook.py}`, `analysis/05_figures/labour_force.R`.
- Repository guidance: `scripts/packets.json`, `rubrics/{style_and_editorial.md,verdict_calibration.md}`. Working preferences and style: `/home/lukas/.config/agent-instructions/{common.md,box.md}`, `/home/lukas/Documents/Coding/style_guides/academic/wallrich_academic_style_guide.md`.
- Review output, reopened for verification: `review/editorial/round1_review.md`.

STATUS: ok
