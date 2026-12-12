# Editorial review, round 1

## 1. What I took from one reading of the abstract

People doing online tasks heard either that their payoff depended on their work or that the person deciding what to pay them had a favourite team. People on both teams put in less work under the second arrangement. The evidence for a loss on the winning side was less convincing when the outcome was how much work people got right. Workers also seemed less sure that working harder would pay. In a separate exercise, people evaluating teams liked the team they were told had done more.

The reanalysis recovered the overall pattern and the effort result survived several changes in how the data were handled. Assigning the instructions gives a reason to attribute the change in effort to the arrangement as a whole. The instructions changed both favouritism and the certainty of a reward. Beliefs could track other influences on effort, and nobody followed a manager through a sequence of decisions to see whether an initial preference grew stronger.

I had to guess whether the difference shown to evaluators came from the workers’ actual performance, whether the two teams were directly compared on effort, and whether restoring omitted cases applied only to the worker experiments.

## 2. What the evidence warrants

**The registered conclusions stand.** The main revision concerns what the checks establish about the mechanism and the narrower comparison that holds reward discretion constant. There is no dispute about a registered label and no request for a new analysis. I relied on the independent Step 4B audit for code correctness, including the work by my own model family in 4A. I checked reporting against the saved outputs, without refitting models.

| Claim | Strongest supported reading | Results and Discussion |
|---|---|---|
| C1 | In these five online experiments, both groups did less work when a stated preference could override performance than when the top performer was guaranteed the bonus, even allowing for variation across studies, although the favoured group’s interval comes close to zero. | §4.1 and §5 support the pooled claim. The authors reported both reductions and their limited single-study power on pp. 1893 and 1896. The new small-sample intervals and rank checks extend previous evidence including the earlier restoration of excluded records. The guaranteed rule concerns instructions. Screening and possible repeated records limit the population inference. |
| C2 | Under the same discretionary rule, disfavoured workers put in less effort than favoured workers across the five experiments, a difference that survives small-sample inference, restored exclusions and rank pooling. | §4.1 and §5 recover the direct comparison on p. 1893, including its value beyond two separate comparisons with control. The workbook estimates that contrast directly with its own pairwise SD. Correct-output uncertainty in §4.3 concerns a different outcome and subset. |
| C3 | In Studies 2–5, both preference conditions predict weaker perceived returns to effort and negative indirect associations with effort even allowing the belief–effort relation to differ by condition, but the data cannot identify a causal pathway or establish a majority share for advantage. | §4.2 recovers the central association from p. 1893 and the direct contrast. It overgeneralises across indirect estimands and undersells the evidence on differences between arms. §5 retains the limits but loses the evidence for negative indirect associations and treats precision as the reason stress cannot be identified. |
| C4 | In the 107 retained participants with management experience, mean warmth, competence and all three work preferences favoured the category described as working harder, consistent with the authors’ conditional prediction, while prior attitudes, change from an equal-effort baseline and feedback into decisions remain unknown. | §4.4 and §5 distinguish the ratings on pp. 1894–1895 from the stronger abstract claim on p. 1890. The two reconstructions agree at printed precision. No eligible robustness check tested C4. The twelve excluded records and open responses are unavailable. |

**Title and abstract.** The title identifies the new check and the experimental scope, and appropriately separates effort from causal mediation and feedback. The abstract fairly reports the directions, translation, partial manager coverage and uncertainty on correct searches. It leaves the central within-discretion comparison implicit and risks conflating a sensitivity threshold with the observed association. The precise origin of the stimulus, share intervals, prediction interval and detailed discrepancy counts can stay in the body. Nothing requires a second numerical comparison in the abstract.

## 3. Findings for revision

Each location below is the single home for that correction. Where the same fact feeds several displays, correct the underlying presentation once. Preserve frozen protocol and verdict text as historical material.

### E01 · HARD · manuscript/manuscript.qmd — Abstract, comparison behind the gap

- Verbatim quote: "do favoured workers slack off alongside disfavoured ones, and does that effort gap entrench bias?"
- The two estimates against control do not test the gap the question invokes. The close implies that changed discretion compromises every comparison. Readers could infer that there is no direct evidence of a disadvantage penalty once discretion is held constant. T1-01.json, cells.dis_adv.alternative, gives −0.274 [−0.487, −0.060] with discretion shared by both arms. The 12% is information supplied to a separate sample, with its Study 4 derivation unresolved in T2-02.json, gap_status.
- **Goal.** Make the direct ordering and the distinction between the observed comparison and the vignette clear in words, retaining the paired change in the control comparisons.

### E02 · HARD · manuscript/manuscript.qmd — Abstract, mediation conclusion

- Verbatim quote: "modest unobserved confounding can eliminate the measured mediation link"
- This invites the inference that adjustment actually erased the measured association. T1-02.json, interaction.effects, retains both negative total indirect associations. T1-06.json, rho_star, quantifies hypothetical confounding sufficient to null the linear causal interpretation under a single-mediator model. No such confounder was measured or removed.
- **Goal.** Give the surviving association and the limit on causal interpretation equal clarity. Keep the hypothetical nature of the sensitivity calculation explicit.

### E03 · HARD · manuscript/manuscript.qmd — §2.1, outcome and incentive definitions

- Verbatim quote: "rated the groups on −3 to +3 bipolar scales for warmth, competence, and preferences to work with, hire, and promote or award a bonus"
- The paper (pp. 1896–1897) distinguishes promised rules from payment. Mechanical Turk workers received the full bonus regardless of performance. The manager sample had management experience, responded on 1–7 scales and supplied six items each for warmth and competence, plus three individual preferences. The analysts recoded the items around zero in favour of the ostensibly harder-working group. The randomised colour indicated reported effort, not a manager’s pre-existing favourite. The release already orients the items (analysis/01_anchor/PATCHES.md, Study 6 scoring).
- **Goal.** Establish once what was announced, experienced, rated, combined and recoded, so results cannot be read as real payment decisions or observed manager behaviour.

### E04 · HARD · manuscript/manuscript.qmd — §2.3, scope of the external review

- Verbatim quote: "with independent paper-only review from ReviScope during planning"
- The remit is described as achieved. Supplement E documents a partial run, a live listing in verification-consistency-4#28 and a script download in verification-social_psychology_context-1#37–#40. The 11 consistency findings were quarantined, ten entered post-lock triage and one was beyond the cap. The main text implies all eleven entered triage and mentions only the listing. See protocol/postlock_external_candidates.md, Routing reason, and step4_code_audit.md §5. This evidence does not show that raw worker outcomes entered the registered checks.
- **Goal.** Distinguish remit from actual access and the retained outcome-blind subset from excluded material. Use E as the detailed account. Avoid unconditional paper-only attribution in the shared authorship description.

### E05 · HARD · manuscript/manuscript.qmd — §3, adjudication of manager means

- Verbatim quote: "where adjacent intervals and Supplementary Tables 24–25 confirm 1.08 through 1.69"
- The malformed figures are on p. 1894. The adjacent intervals and both reruns support the centred values, but SI Table 25 reports 5.42 and 5.69 for work-with and promotion/bonus on the uncentred metric. Subtracting the midpoint of four yields 1.42 and 1.69. See protocol/tier1_plan.md §e, reproduction items, review/judgements.json C4.known_result, [Torka et al., Tables 6–7](https://www.econstor.eu/bitstream/10419/339569/1/I4R-DP288.pdf), and concordance.json, p5_s6_workwith_b and p5_s6_promote_b.
- **Goal.** Credit the prior diagnosis and state which evidence confirms which scale. The centring issue does not reverse a preference or create additional failed targets.

### E06 · HARD · manuscript/manuscript.qmd — §3, exhibit counts

- Verbatim quote: "the abstract and Figure 2 caption include the unassigned Study 1 row omitted from Table 1"
- This assigns a specific counting operation to the authors. The abstract’s 1,184 matches released rows. Figure 2’s 102 and 1,042 match flagged counts. Table 1’s 101 and the fitted 1,041 align with requiring assignment. concordance.json, fig2_s1_n and fig2_meta_n, explicitly leaves the caption convention unresolved. See T1-03.json, exclusions[0], and original pp. 1890, 1892–1894.
- **Goal.** Distinguish numerical reconciliation from knowledge of how the captions were made. Preserve the consequence for the fitted sample.

### E07 · HARD · manuscript/manuscript.qmd — §3, author-code assessment

- Verbatim quote: "omission of the Study 6 work-outcomes composite t test from Supplementary Table 25"
- The table reports it. The do-file omits it and the translation supplies it (analysis/01_anchor/targets.R, manager_composite, and step4_code_audit.md §1). Unreleased score-preparation code also differs from a demonstrated coding error. The invalid calls at 232 and 241 invalidate comparisons at 233 and 242. The empty tests at 303–304 fail separately. None prevents the focal target fits. No package defect was established.
- **Goal.** Attribute omissions and failures to the correct source and distinguish runnable focal estimates, failed auxiliary commands, supplied tests and unavailable preparation history.

### E08 · HARD · manuscript/supplement.qmd — D, attribution of cross-implementation differences

- Verbatim quote: "all 53 machine-tolerance differences between the translated original code and clean-room recode trace cleanly to condition adjustment in the separate slope regressions, rebuilt within-arm standardisation, REML versus ML with t versus z reference, and unresidualised OLS reduced-model variance"
- The count is right and the four-cause account is false. Counterexamples in concordance.json, anchor_vs_recode.attribution, include p1_n_total_s1_5 and tab1_s1_n_total (assignment requirement), p4_meta_adv_ctrl_ci_lo (literal 1.96 versus normal quantile), p5_s6_warmth_b (available-item scoring), and stab15_log_adv_diff_se (helper covariance). T2-01.json separates meta, managers and mediation. These discrepancies include differences invisible at print precision. In particular the two manager reconstructions are not identical to machine tolerance.
- **Goal.** Give one accurate account of the full set using S8’s cause classes. Limit the summary in §3 to what that account establishes. Keep cross-rerun differences distinct from unresolved discrepancies against print.

### E09 · HARD · manuscript/manuscript.qmd — §4.1, study weights and individual-study pattern

- Verbatim quote: "Study 5 supplies 518 of 1,041 analytic workers and slightly over half the pooled weight in every contrast."
- Normalising T1-01.json, cells.*.anchor.by_study.weight, gives 51.16%, 49.86% and 49.94% in Figure 2 order. Only one exceeds half. The token/search separation is also imperfect for advantage versus control (Study 2 −0.301, Study 4 −0.332). The authors had already reported strict ordering and similar raw and square-root pooled results on p. 1893. [Torka et al., Table 10](https://www.econstor.eu/bitstream/10419/339569/1/I4R-DP288.pdf) previously found pooled stability on restoring exclusions.
- **Goal.** Retain the importance of the largest study, avoid universal task or weight claims, and distinguish the new inference and rank comparisons from earlier findings.

### E10 · HARD · manuscript/manuscript.qmd — §4.1, strength of evidence against the benchmark

- Verbatim quote: "all three contrasts stayed strictly negative and well above their half-estimate descriptive benchmarks"
- The estimates are unchanged and meet the benchmark in magnitude. Every oriented lower confidence limit lies below it (0.196 vs 0.245, 0.015 vs 0.113, 0.060 vs 0.137). T1-01.json, cells.*.alternative.ci, and verdicts.json, T1-01-C1/C2 cells.margin, support exclusion of zero only. The advantaged interval comes particularly close to zero.
- **Goal.** Separate the point-estimate criterion from the interval criterion. Avoid suggesting that losses smaller than half the estimate have been excluded.

### E11 · HARD · manuscript/manuscript.qmd — §4.1, log-scale rationale

- Verbatim quote: "the original supplement’s cross-scale AIC and BIC comparison omitted the Jacobian adjustment"
- SI §7.1, Table 20 (printed p. 32, PDF p. 33) ranks fits across response scales. The published account provides no common-scale calculation. The translated commands around 320–348 show separate fits and likelihood-ratio tests. They do not establish how the published information criteria were prepared. See protocol/postlock_external_candidates.md PX-10, especially its counterargument, and choice B7.
- **Goal.** Identify the undocumented comparability step and its consequence for that rationale. Do not infer an unseen computation or dismiss the authors’ other reasons for log scaling (p. 1897).

### E12 · HARD · manuscript/manuscript.qmd — §4.2, first paragraph

- Verbatim quote: "the indirect association between biased-manager assignment and standardised log effort through the perceived effort–reward slope survived every registered specification check"
- Study 2 contributes standardised tokens, not log tokens (step4_code_audit.md §1, identical effort fields in Studies 1–2). The decision-bearing products use the treated-arm slope. With the control slope the pure indirect intervals include zero for both arms, [−0.191, 0.012] and [−0.251, 0.015] (T1-02.json, interaction.effects.*.PNIE). The interaction F(2, 933) belongs to all 939 rows, despite its juxtaposition with the 843-row subset. The signed products became more negative.
- **Goal.** Define the mixed outcome once for all mediation displays, identify the preserved total indirect result and its contrasting diagnostic, and attach the interaction test to the correct sample.

### E13 · HARD · manuscript/manuscript.qmd — §4.2, profile construction and deletion

- Verbatim quote: "altered all indirect estimates by at most 0.001"
- T2-03.json, before/after.interaction.adv.estimate, changes from −0.19065173 to −0.18959912, an absolute change of 0.00105261. The stated upper bound rounds down. Also, telescoping holds for complete adjacent differences. It explains reliance on endpoints, not why respondents clustered at extremes. The incomplete profile used available differences, which permits 32.5 (T1-05.json, accounting and out_of_range). The uppermost advantaged increment has an interval spanning zero.
- **Goal.** Describe the retrospective shift at honest precision, retain its negligible consequence, and keep the endpoint identity, empirical ceiling and incomplete-profile exception distinct.

### E14 · HARD · manuscript/manuscript.qmd — §4.2, differential mediation

- Verbatim quote: "Fieller 95% intervals across 20,000 resamples for the mediated shares are wide and both overlap 50%"
- This is correct for the separate majority questions. A distinct paired result is missing from the interpretation. In T1-04.json, indirect_difference is −0.047 [−0.078, −0.015] and bootstrap.dis_minus_adv_percentage_points is −33.53 [−234.25, −0.16]. The latter interval barely excludes zero and is extremely wide. The nonnegative_T_adv fraction is 0.0042, below the registered 0.025 limit. The disadvantaged fitted indirect component is more negative in SD units yet accounts for a smaller fraction of its larger total. On p. 1893 the authors suggested stress tentatively.
- **Goal.** Separate evidence about relative shares from the two majority tests and from identification of any psychological mechanism. The unmeasured pathway remains unidentified even with precise shares.

### E15 · HARD · manuscript/manuscript.qmd — §4.3, output and accuracy

- Verbatim quote: "Analysing this non-independent secondary outcome from the same Studies 3–5 participants reduces precision for the two smaller contrasts"
- T1-08.json, cells.adv_ctrl and dis_adv, gives almost unchanged interval widths (about 0.33 SD on both outcomes). Both raw-attempt intervals already include zero. The main shift is smaller point estimates in separately standardised outcomes. The authors reported r = .91 (p. 1896), explained the focus on effort, and explicitly acknowledged the omission in SI §4 (printed p. 21). Only Studies 4–5 preregistered the outcome. Accuracy is a mean of individual ratios over self-selected attempts. Those means alone cannot decompose the difference in total correct answers. The original p. 1893 also reported the Study 3 accuracy advantage in the opposite direction.
- **Goal.** Credit the prior rationale and correlation, retain the paired raw-attempt comparison, distinguish an imprecise estimate from a loss of precision, and avoid treating the descriptive accuracy pattern as an established offset. Keep the original registration scope attached to the output analysis.

### E16 · HARD · manuscript/manuscript.qmd — §5, interpretation of the worker manipulation

- Verbatim quote: "Losing a guaranteed performance return can lower effort even under a category-neutral arbitrary manager"
- The stated counterfactual is precisely the missing arm (protocol/tier1_plan.md §a, C1 unresolved threats, and protocol/external_candidates.md X-01). The data demonstrate the combined instruction effect and a direct contrast between the two preference directions. They supply no separate estimate of a neutral manager’s discretion.
- **Goal.** Treat the proposed explanation as a possibility and preserve the evidence for differential effort under common discretion.

### E17 · HARD · manuscript/manuscript.qmd — §5.1, registration claim

- Verbatim quote: "pre-registering every check before opening outcome data"
- protocol/tier2_tickets.md and step4_code_audit.md §5 place three diagnostics after access, including two concerning Study 4. §3 calls both Study 4 investigations separate diagnostics but both belong to T2-02. Only the eight registered checks precede raw-data access. The independent review also had access exceptions.
- **Goal.** Bound the registration assurance to the planned checks. Keep later investigations retrospective, with no role in the registered ratings.

### E18 · HARD · manuscript/manuscript.qmd — Table 2, reference and scale key

- Verbatim quote: "both columns share the anchor OLS model tested directly by Wald t."
- T1-04.json, cells.direct_difference, gives a normal baseline and a t alternative with 935 df. They coincide at displayed precision. More broadly, the table does not identify the untransformed attempts baseline, the rebuilt scores for T1-05/06/08, the control referent for indirect estimates, or which group positive manager scores favour. T1-07 maps d under a normal approximation, whereas the observed rank statistic credits half a tie. Its baseline has no test in the p column. The n of 1,041 describes the three-arm pool, not the number entering each pair (T1-01.json, anchor.by_study.n1/n2).
- **Goal.** Make the table independently interpretable with a concise model and source key. Distinguish true paired tests from a change of sample, an approximate scale mapping and a reproduced mean without an alternative.

### E19 · HARD · manuscript/supplement.qmd — C, reference models and operational rules

- Verbatim quote: "Operational specifications supporting full reproducibility are as follows."
- The translated KHB helper in S7 uses N, while the registered mediation reference uses n−3 for its mediator and n−4 for outcome equations. For example, concordance.json, stab15_log_adv_diff_se.reproduced.value, gives 0.03217245 versus 0.03218064 in T1-02.json, cells.adv_tnie.anchor.se. Calling Figure 1’s full baseline the translated fit conceals the difference. The two sides of T1-02 share the registered variance convention. S5 gives changes without defining the paired equations, covariance or several eligibility conditions.
- **Goal.** Distinguish the registered refit from the translated reproduction at source. Supply the operational details in protocol/tier1_plan.md §b, especially the residualised reduced equation, product variance, rank and arm gates, absolute correlation gate, and paired replacement of both T1-08 fits on failure of either. Keep the accepted boundary fit separate from a warning. Map each bootstrap seed to its check.

### E20 · HARD · manuscript/supplement.qmd — C, mediation-share and sensitivity rules

- Verbatim quote: "Non-negative adv total draws: 0.42%"
- No interpretation rule explains that percentage. protocol/tier1_plan.md T1-04 specifies a joint bootstrap covariance for Fieller sets, the total-effect and boundedness requirements, how 50% answers the “mostly” question and a separate percentile interval for the difference, declared unbounded above 2.5% nonnegative advantaged totals. The 99% successful-draw rule is different. T1-06’s ρ* is the correlation of residuals from the rebuilt mediator and effort regressions on condition, interpreted under the linear sensitivity model. It is neither the observed slope–level correlation nor a gate.
- **Goal.** Define these decisions before the diagnostics, distinguish descriptive tests from label criteria, and make clear which model each quantity concerns.

### E21 · HARD · manuscript/supplement.qmd — Table S12, populations and comparisons

- Verbatim quote: "except the Studies 3–5 subset (n = 843) and complete-profile bridge (n = 934)"
- The four pooled increments use 838 complete search profiles (T1-05.json, steps[4].n_rows, 68 + 258 + 512), a third subset. These are differences from control in changes between ratings. The separate 843-row result belongs to T1-02. The two rows labelled “Matches shipped all-rows fit” change from −0.1471 and −0.1940 to −0.1515 and −0.1986 (shipped_all and shipped_bridge, estimates.*.I). The table also places within-arm correlations under “95% interval”.
- **Goal.** Identify the participants, control subtraction, units and inference family by row, distinguish similarity from equality, and keep correlation estimates out of interval cells.

### E22 · HARD · manuscript/supplement.qmd — C, coverage of registered secondary outputs

- Verbatim quote: "while reporting shipped-field reruns alongside"
- S10 has all 19 decision-bearing comparisons and S13 has the shipped attempts fit. S12 lacks the all-row shipped reference alongside the restricted and rebuilt fits, and the T1-06 bootstrap promised in S19. The planned per-study increment table is reduced to the pooled Studies 3–5 rows. Other saved outputs absent from the purported full account include T1-01 cells.*.reported (untruncated and random-effects checks by contrast), T1-03 exclusions[].arms[].mean_excluded and change, T1-04 bootstrap.statistics, T1-05 accounting and steps by study, T1-06 shipped and bootstrap.statistics, and T1-07 reported.by_study, A_kh and d_equivalent_reference_minus_focal. See the “Reported cells” entries of protocol/tier1_plan.md.
- **Goal.** Restore the promised paired and diagnostic rows, with a precise keyed route to the remaining detailed outputs. Make the file-drawer claim of complete reporting auditable. No new fits are required.

### E23 · HARD · manuscript/supplement.qmd — B, concordance rules and Table S9

- Verbatim quote: "Concordance compares every printed statistic against both the translated original-code run"
- The scope is 139 selected targets, not every statistic published. The text gives the closed-form rule only. Of 136 computable targets, 17 use an optimiser and 13 of these comparisons record no SE for the tolerance (concordance.json, values.*.reproduced.method and anchor_vs_recode.reason). S9 gives two comparisons against print but no separate status for the pair of implementations. Exact/Exact plus K22 for p5_s6_warmth_b and Exact/Exact plus K18 for p4_meta_adv_ctrl_ci_lo cannot be decoded from the rounded values alone. The S8 note points to protocol/concordance_causes.yaml, whereas the file is analysis/04_tier2/concordance_causes.yaml.
- **Goal.** Bound coverage to selected targets, explain the iterative rule and missing-SE handling from the saved comparisons, and make each pair and cause traceable. Separate counts, unavailable source records and diagnostic failures as in §3.

### E24 · HARD · manuscript/supplement.qmd — D, Study 4 count-model diagnostic

- Verbatim quote: "match the opposite columns in Supplementary Table 9a while each model’s printed Wald p values match its own column"
- The diagnostic omits the consequence and the coefficient intervals requested in protocol/tier2_tickets.md, T2-02. T2-02.json, poisson.adv and negative_binomial.adv, gives the same log-count contrast of −0.187 but intervals [−0.273, −0.101] and [−0.398, 0.024], respectively. Both disadvantaged intervals exclude zero. The opposite-column SE match is compatible with a swap. The published p values match the reconstructed Wald tests, but the original table does not document how they were calculated (PX-07). The two gap figures are percentage excesses, 100 × (advantaged/disadvantaged − 1), not ratios themselves. Both intervals contain 12%.
- **Goal.** Show which inference depends on variance choice and what the discrepancy leaves unchanged. Preserve the retrospective status and distinguish failure to reconstruct the exact stimulus from incompatibility with its magnitude.

### E25 · HARD · manuscript/manuscript.qmd — §2.3, Study 6 check selection

- Verbatim quote: "no analytical choice in the released file can plausibly reverse means above one scale point at n = 107"
- The registered conjunction includes warmth (checks.json, C4 combination logic, and Table S3). Its mean is 0.43 [0.26, 0.59], below one. The planning rationale’s range of 1.08 to 1.69 describes the other four outcomes. It cannot justify a blanket lower bound across all five. No registered robustness check was performed.
- **Goal.** Scope the screening rationale to the outcomes it describes, retain warmth, and explain the missing design comparisons without promoting the screening judgement to an empirical robustness result.

### E26 · HARD · manuscript/supplement.qmd — Table S10, decision key

- Verbatim quote: "Benchmark \(\delta\) equals half the same-sample rerun baseline estimate in each cell (descriptive only)."
- S10 shows negative signed baselines and positive margins. Its rank rows name the focal arm first, although the positive statistic favours the reference arm. The prose in A correctly uses absolute magnitudes. S10 lacks a local unit and reference key for the different row families and a definition of the two displayed labels.
- **Goal.** Make positive half-magnitudes, the centred rank scale, arm order, model units and decision rule recoverable without hunting across sections. The underlying labels are correct.

### E27 · SOFT · manuscript/manuscript.qmd — §4.1, exclusions

- Verbatim quote: "within-study Fisher exact tests found no differential exclusion across arms"
- T1-03.json, exclusions[4].arms, shows 11.0%, 18.1% and 13.9% excluded in Study 5 with p = .124. Studies 1 and 3 have no exclusions. The original pooled test was also reported on p. 1896. A failure to detect differential exclusion cannot establish equivalent rates or remove the bias from unknown exclusion timing.
- **Goal.** Credit the pooled test and state what the within-study tests and restored estimates add without implying equality.

### E28 · HARD · manuscript/manuscript.qmd — §2.3, eligibility and bootstrap thresholds

- Verbatim quote: "at least 99% finite full-rank bootstrap draws"
- The universal threshold conflates decision-bearing fit gates with secondary interval checks. protocol/tier1_plan.md T1-02 and T1-04 require at least 4,950 and 19,800 valid draws, respectively, for those bootstrap summaries. T1-06 specifies a bootstrap diagnostic without that threshold. The registered labels use deterministic inference. The correlation check concerns absolute correlations overall and by arm. T1-02, T1-04 and T1-06 JSON bootstrap.failed all equal zero.
- **Goal.** Give the pass and failure consequences for the right outputs. Keep successful execution distinct from substantive support, especially for the two uncertain output contrasts.

### E29 · HARD · manuscript/manuscript.qmd — §4.4, Study 6 sample and scope

- Verbatim quote: "omitted the twelve excluded managers and open-ended responses"
- The sentence attributes a release limitation to the study. The paper reports 119 recruits and 107 analysed, describes asking the questions on p. 1897 and summarises responses on p. 1894. The records are absent from the deposit. Similarly, “identically reproduced every preference rating” overstates a comparison of aggregate means from already oriented records (T2-01.json, managers, and PATCHES.md). The promotion item also permits a bonus.
- **Goal.** Separate what the study measured, what was released, and which summaries reproduced at printed precision. Keep missing baseline attitudes and absent follow-up decisions as design limits.

### E30 · HARD · manuscript/manuscript.qmd — §5, summary of the mediation result

- Verbatim quote: "too imprecise in share terms to separate decoupling from unmeasured stress"
- Even exact shares could not identify a stress pathway. Conversely, readers of the summary miss the model evidence for the measured pathway that did survive. See review/judgements.json, C3.takeaway and limits, and T1-02.json, interaction.effects.*.TNIE. The original interpretation on p. 1893 was tentative about stress.
- **Goal.** Carry forward the association supported by the registered models and distinguish uncertainty about its size from the absence of a stress measure.

## 4. Verification record and files opened

- **M1–M3.** Checked the four claims against the paper and the audit. Reconciled all 19 estimates, interval pairs, available p values and margins in Table 2 and S10, including the 0.5 rank shift. The primary rows are eligible. The two uncertain comparisons are both T1-08 and leave the core ratings unchanged. Figures 1 and 2 give the correct main direction, with the qualifications above. No subtraction of different standardised effects is needed.
- **M4–M5.** S1 agrees with the locked digests in results/verdicts.json. S2’s hierarchy, S4’s three Qualified ratings and one Untested rating, and S6’s eight distinct choices agree with the saved judgements. Only B4 is rated Inferior. No Bayes factor, equivalence decision, stochastic reproduction tolerance or tested adjacent decision threshold applies. The original power target is distinguished from the reproduction’s descriptive margin. S9 contains all 139 target IDs. I verified the two columns against print and the underlying numerical reruns. The translated counts are 121 exact, six minor and nine material among 136 computable targets. The recode has 109 exact. The three unavailable targets all concern one recruitment total. No diagnostic exclusion changes those counts.
- **M6–M7.** The three retrospective tickets are present in D and the ten data-aware candidates in S16 stay outside the registered ratings. S18 and S19 have 23 proposals and 12 disagreements. S20 distinguishes scheduled work from completed work, and human attestations remain open. I found no claimed completed cold replay. The prose audit has zero hard and zero soft findings, including no reported scraping warning. The 6B packet excludes Quarto sources and report helpers, so I could check typed numerical provenance and the mechanical report, but could not independently inspect every binding. The original SI was outside this packet. For its contents I used the registered extracts, concordance, 4B audit and prior reproduction. The main paper was checked directly.
- **M8.** All 20 rendered references have verified records in review/reference_check.json. I checked the 17 journal records against Crossref, the deposit against DataCite, [Torka et al. against EconStor](https://www.econstor.eu/handle/10419/339569) and [VanderWeele’s title, publisher, year and ISBN against the book record](https://www.harvard.com/book/9780199325870). No unchecked citation identified. The original article’s pagination key is consistent. The standalone PDFs’ extracted texts concatenate exactly to the combined PDF. I inspected page images for all 30 combined pages. The dense landscape tables remain on the page, with the interpretive exceptions above.

### Inputs opened

- First and alone before saving §1, review/editorial/abstract.txt. Then review/editorial/manuscript.txt, supplement.txt, outline.md and stage1_editorial.md in that directory.
- manuscript/rendered/manuscript.pdf, supplement.pdf and manuscript_with_supplement.pdf. intake/paper.pdf and intake/claims.md.
- protocol/tier1_plan.md, checks.json, tier2_tickets.md, external_candidates.md and postlock_external_candidates.md.
- review/step4_code_audit.md, verdicts.md, judgements.json and reference_check.json. results/verdicts.json, concordance.json, prose_audit.json, tier1/T1-01.json through T1-08.json and tier2/T2-01.json through T2-03.json.
- I scanned the analysis tree for the audit and reporting conventions. Files opened were analysis/run.sh, 01_anchor/{PATCHES.md, anchor.R, anchor.log, estimators.R, run.sh, scoring_checks.R, stata_commands.R, targets.R, translated_do.R, workbook.R}, 02_recode/{RECODE_NOTES.md, recode.R, run.sh}, 03_tier1/{PERFORMANCE.md, bootstrap.R, common.R, mediation.R, meta.R, output.R, pilot.R, profiles.R, run.R}, 04_tier2/{concordance_causes.yaml, conventions.R, run.R} and 05_figures/core.R.
- Repository rubrics/style_and_editorial.md, rubrics/verdict_calibration.md, scripts/packets.json and scripts/review_text.py. Quotation verification also checks review/editorial/snapshot.json and hashes the two standalone rendered HTML files. Shared common.md and box.md instructions and wallrich_academic_style_guide.md. External bibliographic records as above, including the linked I4R Discussion Paper 288 PDF.

STATUS: ok
