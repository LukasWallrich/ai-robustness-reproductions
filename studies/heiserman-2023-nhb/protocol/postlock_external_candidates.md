# Post-lock external candidates

Ideas from the paper-only external review whose generating or verifying stage may have inspected the study's released code, data, supplement, or (in blind-to-prior mode) prior published critiques. Forbidden from Step 2 pre-lock planning packets; reviewed post-lock in Step 4A as data-aware Tier 2 diagnostic candidates only (never promoted to Tier 1).

The review is partial: some stages did not finish, so a missing topic is not a clean one. 10 candidate(s) routed for Step 4A post-lock diagnostic review.

## PX-01 (major)

- **Blinding status:** data-aware
- **Routing reason:** Module verifying stage verification-consistency-4#28 directly fetched https://api.osf.io/v2/nodes/wy7nr/files/osfstorage/ and retrieved the live OSF repository file listing (combined data OSF.dta, manager survey data OSF.dta, replication code.do), though file contents were not downloaded; while finding content aligns with verification-consistency-1 (clean), the provenance log scopes verification at module level (and review-consistency#7 / verification-consistency-4#27 also attempted api.osf.io/v2/nodes/wy7nr).
- **Concern:** The reported flow leaves the randomized denominators, condition-specific losses and rule-specific exclusions unresolved.
- **Reasoning:** The reporting summary says that consent refusals and incomplete studies were dropped from the dataset, but gives no counts for either stage or their position relative to randomization. Methods list failed checks as the exclusion rule. The reporting summary also names suspicion of the treatment. The checklist confirms exact group counts, yet the supplied results give study totals and do not expose the allocation, loss and analysis counts for each preference arm, all six Study 5 cells, or the two Study 6 vignette assignments. The omnibus exclusion tests can be checked from their statistics but cannot recover those counts or tell readers whether any one cell lost proportionately more observations.
- **Counterargument:** Suspicion may be what the authors mean by failing a manipulation check, and the two aggregate tests agree that exclusion rates did not clearly differ across the pooled worker conditions. This still leaves the pre-analysis stages and study-by-condition denominators unspecified. The linked data and syntax could resolve some of this, but the OSF endpoints could not be opened during this audit.
- **Suggested remedy:** Provide one study-by-condition flow table with entry, consent, randomization, completion, rule-specific exclusions and outcome-specific analysis counts. Identify how suspicion was coded and handled, including how overlapping exclusions were counted.
- **Source (manuscript, p. 7):** “Participants were excluded from the analytic samples if they failed any of these checks.”
- **Source (manuscript, p. 11):** “or if they indicated suspicion of the experimental treatment.”
- **Source (manuscript, p. 11):** “Participants who declined consent or did not complete the study to the end were dropped from the dataset.”
- **Source (manuscript, p. 10):** “The exact sample size (n) for each experimental group/condition, given as a discrete number and unit of measurement”
- **Source (supplement, p. 3):** “Exclusion was also not related to condition, as exclusion rates did not differ across conditions (F(2,1180)=1.66, p=.191).”
- **Source (manuscript, p. 7):** “attention check, bot check, comprehension checks and a manipulation”
- **Source (manuscript, p. 7):** “Exclusion rates did not differ significantly across conditions”
- **Source (supplement, p. 3):** “(F(2,1180)=1.66, p=.191)”

## PX-02 (major)

- **Blinding status:** data-aware
- **Routing reason:** Module verifying stage verification-consistency-4#28 directly fetched https://api.osf.io/v2/nodes/wy7nr/files/osfstorage/ and retrieved the live OSF repository file listing (combined data OSF.dta, manager survey data OSF.dta, replication code.do), though file contents were not downloaded; while finding content aligns with verification-consistency-1 (clean), the provenance log scopes verification at module level (and review-consistency#7 / verification-consistency-4#27 also attempted api.osf.io/v2/nodes/wy7nr).
- **Concern:** The mediation figure's sample size and the reported degrees of freedom for the effort–reward association do not identify the samples used for those analyses.
- **Reasoning:** Studies 2–5 contribute 96 + 68 + 258 + 518 = 940 analyzed participants, while Studies 3–5 contribute 844. Figure 3 labels the KHB model N = 844 even though the text and Supplementary Table 15 say that the primary model pools Studies 2–5. Conversely, the number-search-only association is reported with df = 936, exceeding the 844 participants available in those studies for a participant-level analysis. Study 2's df = 94 is compatible with a simple regression on 96 participants. The primary mediation percentages and the number-search association cannot both be traced to their stated analysis samples.
- **Counterargument:** The figure may have inherited the sample size for the number-search-only sensitivity analysis, and df = 936 is numerically compatible with a four-parameter model on all 940 participants. These are plausible reporting mix-ups. They point to different samples and do not establish which model supplied each result.
- **Suggested remedy:** Give the contributing studies, actual N, model formula and degrees of freedom for each association and KHB model, and correct Figure 3 and the Results from those outputs.
- **Source (manuscript, p. 4):** “Pooling data from Studies 2–5, we added the effort–reward slope”
- **Source (manuscript, p. 4):** “and number searches (Studies 3–5: d.f. = 936, P < 0.001, standardized β = 0.18, 95% CI: (0.12, 0.24)).”
- **Source (manuscript, p. 4):** “T op: Study 2 (N = 96). Bottom: Studies 3–5 pooled (N = 844).”
- **Source (manuscript, p. 5):** “Error bars are 95% CI. N = 844. Results were obtained from mediation analysis using ‘khb’ in Stata51.”
- **Source (supplement, p. 25):** “(we standardize IVs and DVs for each study, then pool all four samples).”
- **Source (manuscript, p. 4):** “Pooling data from Studies 2–5, we”
- **Source (manuscript, p. 4):** “and number searches (Studies 3–5: d.f. = 936, P < 0.001,”
- **Source (manuscript, p. 5):** “Error bars are 95% CI. N = 844. Results”
- **Source (supplement, p. 25):** “(number searches) by effort-reward slope. All variables are standardized and Studies 2-5”

## PX-03 (major)

- **Blinding status:** data-aware
- **Routing reason:** Module verifying stage verification-consistency-4#28 directly fetched https://api.osf.io/v2/nodes/wy7nr/files/osfstorage/ and retrieved the live OSF repository file listing (combined data OSF.dta, manager survey data OSF.dta, replication code.do), though file contents were not downloaded; while finding content aligns with verification-consistency-2 (clean), the provenance log scopes verification at module level (and review-consistency#7 / verification-consistency-4#27 also attempted api.osf.io/v2/nodes/wy7nr).
- **Concern:** The Study 4 results do not identify the calculation behind the 12% effort difference presented to Study 6 managers.
- **Reasoning:** The printed Study 4 contrast for disadvantage versus advantage is −1.04 attempts on the raw scale, −.22 on the log-attempt scale and −.10 in the log-link count models. Exponentiating the latter two gives illustrative advantage-over-disadvantage gaps of 24.6% on the geometric-mean scale and 10.5% under the count-model link. For the raw means, enumerating allocations compatible with the three rounded OLS standard errors under a common residual variance, then using the reported grand mean and contrasts, gives a conservative rounding range of about 10.5–10.7% with the disadvantaged group as denominator. These checks cannot reproduce 12% under the stated assumptions. The comparison carried from Study 4 to Study 6 therefore remains unidentified.
- **Counterargument:** The vignette could use correct searches, another recorded outcome, an earlier analysis sample, or another denominator. The raw reconstruction assumes conventional homoskedastic standard errors. Those possibilities are why this is a request for the actual calculation, not a determination that 12% was computed incorrectly.
- **Suggested remedy:** Report the Study 4 outcome, analytic sample, two source means or fitted values, denominator and transformation used to obtain the vignette's 12%.
- **Source (manuscript, p. 8):** “(randomly varied) tended to put in 12% more work than the other type. We drew this statistic directly from the results of the disadvantaged and advantaged conditions of Study 4.”
- **Source (supplement, p. 17):** “Supplementary Table 9b—Unstandardized contrasts between conditions, across studies, variable transformations, and model types.”
- **Source (supplement, p. 31):** “Supplementary Table 19—Descriptive statistics for effort variables with raw scores and log- and square-root transformations.”
- **Source (manuscript, p. 8):** “We drew this statistic directly from the results of the disadvantaged”
- **Source (manuscript, p. 5):** “tends to put in 12% more work than the other (see Methods)”
- **Source (supplement, p. 17):** “Supplementary Table 9b—Unstandardized contrasts between conditions, across”
- **Source (supplement, p. 31):** “Supplementary Table 19—Descriptive statistics for effort variables”

## PX-04 (major)

- **Blinding status:** data-aware
- **Routing reason:** Module verifying stage verification-consistency-4#28 directly fetched https://api.osf.io/v2/nodes/wy7nr/files/osfstorage/ and retrieved the live OSF repository file listing (combined data OSF.dta, manager survey data OSF.dta, replication code.do), though file contents were not downloaded; while finding content aligns with verification-consistency-2 (clean), the provenance log scopes verification at module level (and review-consistency#7 / verification-consistency-4#27 also attempted api.osf.io/v2/nodes/wy7nr).
- **Concern:** The abstract's claim that the managers lacked a priori discriminatory attitudes is stronger than the reported eligibility, randomization and measures establish.
- **Reasoning:** The Methods specify management experience, arbitrary category labels, random assignment of the higher-effort color, and judgments collected after exposure. The neutral response option is a scale reference. It supplies no observed baseline and no eligibility screen for prior category preferences. Color counterbalancing addresses a fixed color preference in the aggregate, but cannot establish that individual participants held no prior discriminatory attitudes.
- **Counterargument:** The category labels are novel and their link to effort is randomized, so an existing preference for the actual advantaged worker category is unlikely to explain the aggregate result. The abstract may intend that narrower point. It currently makes a claim about the attitudes of the participants themselves.
- **Suggested remedy:** Describe the categories as arbitrary, counterbalanced and introduced without their discrimination history. Retain the claim about prior attitudes only if the measure and result supporting it can be reported.
- **Source (manuscript, p. 1):** “managers (N = 119) who did not have a priori discriminatory attitudes”
- **Source (manuscript, p. 8):** “two groups, labelled arbitrarily as Red and Blue workers.”
- **Source (manuscript, p. 8):** “In Study 6, we used single-sample t-tests to assess whether variable means differed from the median response option (0)”
- **Source (manuscript, p. 1):** “differential, managers (N = 119) who did not have a priori discriminatory”
- **Source (manuscript, p. 8):** “that we were studying two groups, labelled arbitrarily as Red and Blue”
- **Source (manuscript, p. 5):** “group to avoid any potential biases associated with one colour versus”
- **Source (manuscript, p. 8):** “In Study 6, we used single-sample t-tests to assess whether variable”

## PX-05 (major)

- **Blinding status:** data-aware
- **Routing reason:** Module verifying stage verification-consistency-4#28 directly fetched https://api.osf.io/v2/nodes/wy7nr/files/osfstorage/ and retrieved the live OSF repository file listing (combined data OSF.dta, manager survey data OSF.dta, replication code.do), though file contents were not downloaded; while finding content aligns with verification-consistency-2 (clean), the provenance log scopes verification at module level (and review-consistency#7 / verification-consistency-4#27 also attempted api.osf.io/v2/nodes/wy7nr).
- **Concern:** The headline claim of a demonstrated self-fulfilling process goes beyond the outcomes and comparison reported for Study 6.
- **Reasoning:** The worker experiments vary a stated manager preference and observe effort. Study 6 tells a separate sample about an effort gap, randomizes which label has higher effort, then compares ratings with a neutral midpoint. The pieces support a plausible pathway. The reported analysis has no equal-effort comparison, originating managerial competence stereotype, observed differential treatment decision or subsequent change in the managers' beliefs. Those premises are needed to describe the feedback process as demonstrated rather than describe what the paired experiments show.
- **Counterargument:** H4 is expressly conditional on presenting an effort gap, and the directional ratings do support that prediction in the vignette. Arbitrary label counterbalancing reduces stable color-based explanations. The Discussion hedges later entrenchment with 'probably'. These qualifications do not supply the feedback outcome claimed as demonstrated in the abstract and limitations.
- **Suggested remedy:** State that managers favored the group described as working harder and that this could contribute to a self-fulfilling process. Reserve demonstrated entrenchment for a design that observes it.
- **Source (manuscript, p. 1):** “organizations leads to a self-fulfilling prophecy”
- **Source (manuscript, p. 2):** “Given greater effort by the advantaged than the disadvantaged, managers will evaluate the advantaged category as more competent and prefer them over the disadvantaged category for work opportunities and advancement.”
- **Source (manuscript, p. 6):** “our studies demonstrated the basic causal process through which discrimination can be self-fulfilling”
- **Source (manuscript, p. 8):** “We also asked participants whether they would prefer to work with, give a promotion or bonus to and hire Red or Blue types.”
- **Source (manuscript, p. 1):** “organizations leads to a self-fulfilling prophecy: when faced with this effort”
- **Source (manuscript, p. 6):** “demonstrated the basic causal process through which discrimination”
- **Source (manuscript, p. 2):** “Hypothesis 4: Given greater effort by the advantaged than the”
- **Source (manuscript, p. 8):** “In Study 6, we used single-sample t-tests to assess whether variable”

## PX-06 (major)

- **Blinding status:** data-aware
- **Routing reason:** Module verifying stage verification-consistency-4#28 directly fetched https://api.osf.io/v2/nodes/wy7nr/files/osfstorage/ and retrieved the live OSF repository file listing (combined data OSF.dta, manager survey data OSF.dta, replication code.do), though file contents were not downloaded; while finding content aligns with verification-consistency-2 (clean), the provenance log scopes verification at module level (and review-consistency#7 / verification-consistency-4#27 also attempted api.osf.io/v2/nodes/wy7nr).
- **Concern:** The causal wording about the size of the mediation effect outruns the observational role of the measured mediator in the reported procedure.
- **Reasoning:** The random manipulation identifies effects of the manager-preference instructions on the outcomes under the experiment's assumptions. The proposed mediator is a participant report collected before the effort task. The model estimates how much the treatment coefficients attenuate with that report. The abstract states that beliefs mediate the effects and the Results say how much working less is a matter of recognizing lower returns, yet the reported specification supplies no basis for ruling out participant states that affect both belief responses and effort. The remainder likewise does not measure stress or negative affect.
- **Counterargument:** The mediator precedes the effort task, the manipulation shifts it as predicted, and the coefficient attenuation recurs across several transformations. The manuscript uses tentative language for some interpretations, including stress. This supports a mechanism consistent with the data, while leaving the headline causal attribution and quantitative causal shares unresolved.
- **Suggested remedy:** Describe the estimated shares as model-based attenuation consistent with the proposed pathway, and distinguish the unmeasured stress explanation from the fitted remainder.
- **Source (manuscript, p. 1):** “These effects are mediated by employees’ beliefs about how strongly work will impact their chances of reward.”
- **Source (manuscript, p. 4):** “we added the effort–reward slope—the average increase in the expected chance of receiving the bonus for a single-increment increase in per- formance, standardized within studies—as a mediator to a model”
- **Source (manuscript, p. 4):** “working less appears to be mostly a matter of recognizing the lower importance of effort.”
- **Source (manuscript, p. 4):** “over half of the effect of disadvantage may have to do with the negative affect and stress caused by discrimination”
- **Source (manuscript, p. 1):** “are mediated by employees’ beliefs about how strongly work will impact”
- **Source (manuscript, p. 4):** “Thus, for advantaged participants, working less appears to be mostly”
- **Source (manuscript, p. 4):** “over half of the effect of disadvantage may have to do with the negative”
- **Source (manuscript, p. 7):** “After the bonus expectations, participants completed the effort”

## PX-07 (major)

- **Blinding status:** data-aware
- **Routing reason:** Module verifying stage verification-consistency-4#28 directly fetched https://api.osf.io/v2/nodes/wy7nr/files/osfstorage/ and retrieved the live OSF repository file listing (combined data OSF.dta, manager survey data OSF.dta, replication code.do), though file contents were not downloaded; while finding content aligns with verification-consistency-2 (clean), the provenance log scopes verification at module level (and review-consistency#7 / verification-consistency-4#27 also attempted api.osf.io/v2/nodes/wy7nr).
- **Concern:** The Study 4 Poisson and negative-binomial standard errors do not align with their reported p values, leaving the sensitivity of the advantage contrast unclear.
- **Reasoning:** Using a two-sided Wald z test, the printed Poisson pairs −.19 with SE .11 and −.29 with SE .11 give p about .084 and .008, respectively, instead of the reported p < .001 for both. After allowing two-decimal rounding, their smallest possible Wald p values are about .063 and .005. Conversely the smaller SEs printed under negative binomial imply very small Wald p values, whereas the printed p values are .082 and .008. Interchanging these SE columns would fit the overall pattern. Supplementary Table 21 repeats the significance values, not the SEs.
- **Counterargument:** The authors could be reporting a likelihood-ratio test alongside a separate variance estimate. The table gives no such explanation, and the complementary pattern is consistent with a transcription error. The log-OLS results are a separate model and do not settle the count-model comparison.
- **Suggested remedy:** Check the four Study 4 count-model cells against output, report the p-value test and variance estimator, and correct the sensitivity summary if needed.
- **Source (supplement):** “Coefficient in regular font, SE in parentheses, p values in italics, significant p values (<.05) also bold. All tests are two-tailed.”
- **Source (supplement, p. 35):** “The advantage vs. control contrast is generally significant across models in study 4”
- **Source (supplement, p. 16):** “Supplementary Table 9a—Unstandardized contrasts between conditions, across studies, variable transformations, and model types.”
- **Source (supplement, p. 35):** “control contrast is generally significant across models in study 4 and when studies 3-5 are”

## PX-08 (major)

- **Blinding status:** data-aware
- **Routing reason:** Module verifying stage verification-consistency-4#28 directly fetched https://api.osf.io/v2/nodes/wy7nr/files/osfstorage/ and retrieved the live OSF repository file listing (combined data OSF.dta, manager survey data OSF.dta, replication code.do), though file contents were not downloaded; while finding content aligns with verification-consistency-3 (clean), the provenance log scopes verification at module level (and review-consistency#7 / verification-consistency-4#27 also attempted api.osf.io/v2/nodes/wy7nr).
- **Concern:** The manuscript gives incompatible descriptions of the random effects and variable standardization in the mediation analyses.
- **Reasoning:** Methods say participant-level pooled analyses used a study random intercept and specify standardizing effort and effort–reward slope. Supplementary Table 15 describes OLS, calls all variables standardized and labels the outcome number searches despite including Study 2 tokens. Table 16 calls its KHB model mixed effects negative binomial, while the next page says the KHB analyses used no study random effects and locates the mixed-effects sensitivity in Table 17. This obscures which outcome, treatment coding and model produced the reported mediation percentages.
- **Counterargument:** Section 6 and Table 17 strongly suggest that KHB was fitted without study random effects and then compared with mixed models. 'IVs' could refer only to the slope, and 'number searches' may be shorthand for the predominant outcome. Those readings still require readers to override explicit statements in the method and captions.
- **Suggested remedy:** Give the analyzed outcome and exposure coding and exact model specification for each panel of Tables 15–17, including study effects, and align Methods and captions to those specifications.
- **Source (manuscript, p. 8):** “Other analyses that pooled responses across multiple studies used mixed effects models with study ID as random intercept.”
- **Source (manuscript, p. 8):** “we standardized the effort variables and the effort–reward slope variables using within-study pooled standard deviations.”
- **Source (supplement, p. 25):** “(number searches) by effort-reward slope. All variables are standardized and Studies 2-5 pooled. Models use OLS regression.”
- **Source (supplement, p. 26):** “pooled. Model uses mixed effects negative binomial regression.”
- **Source (supplement, p. 27):** “Since KHB does not support mediation with mixed effects, these mediation analyses used models without random effects for study ID.”
- **Source (manuscript, p. 8):** “across multiple studies used mixed effects models with study ID as”
- **Source (manuscript, p. 8):** “easily interpretable, we standardized the effort variables and the”
- **Source (manuscript, p. 5):** “marginal effect of condition on work effort. Error bars are 95% CI. N = 844. Results”
- **Source (supplement, p. 25):** “(number searches) by effort-reward slope. All variables are standardized and Studies 2-5”
- **Source (supplement, p. 25):** “KHB package. Supplementary Table 16 replicates this analysis using mixed effects models to”
- **Source (supplement, p. 27):** “Since KHB does not support mediation with mixed effects, these mediation analyses used models without random effects for”

## PX-09 (major)

- **Blinding status:** data-aware
- **Routing reason:** Finding index aligns directly with batch verification-consistency-4, where verification-consistency-4#28 directly fetched https://api.osf.io/v2/nodes/wy7nr/files/osfstorage/ and retrieved the live OSF repository file listing (combined data OSF.dta, manager survey data OSF.dta, replication code.do), though file contents were not downloaded; earlier sandbox curl attempts (review-consistency#7, verification-consistency-4#27) failed.
- **Concern:** The announced correct-search count is omitted, leaving the effect on actual output unresolved even though the Discussion invokes productivity.
- **Reasoning:** The authors' own table of planned elements marks total correct searches for both Studies 4 and 5. Section 4 explicitly says that total correct was not analyzed, citing its correlation of .91 with attempts. Accuracy per attempt and total correct are different outcomes. Neither that correlation nor the percent-correct analysis supplies the condition contrasts on successful searches, which are the units described as benefiting the organization.
- **Counterargument:** Attempts are a valid target for the paper's primary voluntary-effort question, and the manuscript transparently explains the omission. The effect on successful output is a distinct consequence that matters when the conclusion changes from effort to productivity.
- **Suggested remedy:** Report the planned correct-count contrasts for Studies 4 and 5 or explicitly limit the productivity implication to a hypothesis about downstream output.
- **Source (supplement, p. 29):** “Supplementary Table 18—Summary of pre- registered and non-pre-registered study elements, Studies 4 and 5.”
- **Source (supplement, p. 22):** “We therefore did not analyze the total number of correct number searches, given this redundancy.”
- **Source (manuscript, p. 7):** “with each correct answer benefiting the organization.”
- **Source (manuscript, p. 6):** “If discrimination tends to depress work productivity for ‘all’ workers, even those advantaged by it”
- **Source (supplement, p. 22):** “We therefore did not analyze the total”
- **Source (manuscript, p. 7):** “a series of number searches, with each correct answer benefiting the”
- **Source (manuscript, p. 6):** “If discrimination tends to depress work productivity”

## PX-10 (major)

- **Blinding status:** data-aware
- **Routing reason:** Finding index aligns directly with batch verification-consistency-4, where verification-consistency-4#28 directly fetched https://api.osf.io/v2/nodes/wy7nr/files/osfstorage/ and retrieved the live OSF repository file listing (combined data OSF.dta, manager survey data OSF.dta, replication code.do), though file contents were not downloaded; earlier sandbox curl attempts (review-consistency#7, verification-consistency-4#27) failed.
- **Concern:** The reported AIC/BIC ranking cannot justify the preferred log model until the likelihood scale used for the comparison is established.
- **Reasoning:** The supplement compares Gaussian fits to raw, log and square-root responses with count models, then describes log-OLS as reliably best. The text gives no common-scale likelihood operation. As an illustrative check, treating the printed Study 3 Gaussian AICs as native-scale AICs and applying continuous change-of-variable corrections gives log AIC about 521.25 and square-root AIC about 502.99, versus the reported raw AIC 509.02. This uses N = 68, mean log count 2.39, the corrections 2Σlog(y) for log and 2N log(2) + Σlog(y) for square root, and no correction for raw. It reverses the claimed ranking in that study under the stated assumptions. A comparison to count likelihoods would additionally need a common treatment of the observed discrete counts.
- **Counterargument:** A common-scale computation may exist in the unavailable code, and the authors also cite overdispersion, distributional shape and usefulness for synthesis. The calculation is conditional on what the published AICs represent. It shows why the current fit claim requires specification rather than proving which operation the authors used.
- **Suggested remedy:** State how the likelihoods and information criteria were put on a comparable basis and report the corrected ranking, or use the other documented grounds for the transformation without the AIC/BIC superiority claim.
- **Source (supplement, p. 33):** “OLS models using the log-transformed number search scores reliably produced the best fit to the data according to BIC and AIC statistics.”
- **Source (supplement, p. 36):** “two types of models emerge as preferred: OLS with standardized log- transformed counts, and negative binomial models.”
- **Source (supplement, p. 33):** “search scores reliably produced the best fit to the data according to BIC and AIC statistics.”
- **Source (supplement, p. 33):** “Supplementary Table 20—AIC, BIC, and model chi-square values for regression models”
