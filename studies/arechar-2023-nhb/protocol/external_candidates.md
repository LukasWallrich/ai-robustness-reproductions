# External candidates

Ideas from a paper-only reviewer that saw no data, code, memo or earlier result. They are unproven hypotheses with no vote and no protection. Severity is the reviewer's opinion.

The review is partial: some stages did not finish, so a missing topic is not a clean one. 10 additional candidate(s) were routed to post-lock review.

## X-01 (major)

- **Blinding status:** outcome-blind
- **Concern:** Reusing the same headlines standardizes the materials, but it does not establish equal validity of every benchmark label across settings or that country differences represent general differences in discernment.
- **Reasoning:** One benchmark-true stimulus reports an ethnic disparity without identifying its study population. Its source describes evidence from the UK and US. A respondent can reasonably interpret the unsourced claim as applying locally. Under that reading, a cautious response can reflect scope or relevance rather than poor discernment. Such differences can affect country rankings and their associations with national characteristics even when every country receives translations of the same items.
- **Counterargument:** The headline can also be read as correctly reporting the existence of a study. The authors back-translated the materials, deliberately sought globally salient topics and acknowledged differences in familiarity and the limitations of one item pool. Those steps support comparability for this particular task. They leave locally interpreted claims and country-by-headline variation as plausible contributors to differences attributed to national settings.
- **Suggested remedy:** Make the country comparisons explicitly conditional on the item bank and check whether country rankings and national associations persist after removing locally contingent claims or in leave-one-topic-out analyses.
- **Source (manuscript, p. 9):** “avoided headlines that were specific to any of the countries included in the study.”
- **Source (manuscript, p. 9):** “the level of exposure to, and thus familiarity with, any given headline in our study undoubtedly varied substantially across countries.”
- **Source (manuscript, p. 3):** “participants from countries that are more individualistic, have more open political systems, and have lower power distance scores are significantly better at telling true headlines from false headlines”
- **Source (supplement, p. 10):** “Table S1. Headlines excluded and used in the study.”
- **Source (manuscript, p. 3):** “participants from countries that are more”
- **Source (manuscript, p. 9):** “avoided headlines that were specific”

## X-02 (major)

- **Blinding status:** outcome-blind
- **Concern:** The crowd bootstrap estimates ranking performance on a fixed bank of clear-cut headlines. It does not establish operating accuracy on the content for which platforms would apply warning labels or demotion.
- **Reasoning:** The resampling redraws observed ratings while holding the headlines, benchmark labels and mix of clear true and false cases fixed. It captures the effect of crowd size for that design and does not test new articles from a deployment stream, ambiguous items, or error rates at a decision threshold. For illustration, treating misinformation as the positive class, a binary score with 90% sensitivity and 90% specificity has AUC 0.90. At 1% prevalence, code gives 8.33% precision, so most flagged items would be true under those assumptions. This is a hypothetical operating example, not an estimate of platform prevalence or error rates.
- **Counterargument:** The caption interprets AUC as pairwise discrimination, the education split adds evidence across rater groups, and the manuscript acknowledges the use of a single, clear-cut item bank. The proposal is also framed as potential assistance to professional fact-checkers. An earlier study sampled platform-flagged content and is stronger evidence for that use case, but its design and population do not validate the exact crowd-size thresholds across these settings.
- **Suggested remedy:** Frame the reported crowd sizes as performance on the supplied headline bank. Condition the label and demotion implications on validation with independently sampled platform items and acceptable threshold-specific error rates.
- **Source (supplement, p. 11):** “For each headline, we randomly sampled (with replacement) k responses from the target country.”
- **Source (manuscript, p. 9):** “we examined only relatively clear-cut cases of true versus false statements.”
- **Source (manuscript, p. 8):** “may be a potent tool for helping to extend the reach of fact-checking (for example, for informing warning labels or rank - ing algorithm demotion).”
- **Source (manuscript, p. 9):** “clear-cut cases of true versus false statements.”
- **Source (manuscript, p. 8):** “of fact-checking (for example, for informing warning labels or rank -”

## X-03 (major)

- **Blinding status:** outcome-blind
- **Concern:** Immediate, repeated hypothetical sharing ratings leave persistence and transfer to actual sharing unresolved, especially for Tips.
- **Reasoning:** The experiment places treatment immediately before a focused block of 20 survey judgments. A transient response shift can produce the average contrast while having little influence on later decisions in a feed or private messaging environment. The preregistration identifies trial number as a moderator, but the supplied results do not show the treatment-by-veracity contrast over trials or specify whether only headline selection or also presentation order was randomized. The cross-study evidence supporting transfer is intervention- and outcome-specific.
- **Counterargument:** The manuscript acknowledges hypothetical outcomes and calls for cross-cultural field studies. The cited Twitter trial did find a change in the quality of domains subsequently shared, and independent data link the popularity of some headlines in surveys to their popularity on Twitter. These support plausibility. The Twitter trial's endpoint and exposure setting differ from the present survey, and a headline-level intention–behavior association does not validate a treatment effect on behavior.
- **Suggested remedy:** Report presentation order and the planned trial-number analysis, or explain its omission. Limit the direct efficacy claim to immediate survey intentions and distinguish the existing field evidence for the prompt from the evidence for the tips.
- **Source (manuscript, p. 9):** “Another limitation is that our measures of sharing were hypo - thetical.”
- **Source (manuscript, p. 9):** “there is good reason to expect our sharing intentions findings to extend to actual sharing.”
- **Source (supplement, p. 3):** “trial number (1 -20), and importance placed on accuracy.”
- **Source (manuscript, p. 9):** “Another limitation is that our measures of sharing were hypo -”
- **Source (manuscript, p. 9):** “there is good reason to expect our sharing intentions”
- **Source (manuscript, p. 9):** “the Prompt intervention tested here has been shown to affect actual”

## X-04 (major)

- **Blinding status:** outcome-blind
- **Concern:** The accuracy–sharing contrast establishes a gap between arm-level ratings, but it does not identify whether the people inclined to share particular false headlines would themselves recognize those headlines as false.
- **Reasoning:** Randomization identifies the marginal rating distributions under the two questions. The within-participant, within-headline overlap between willingness to share and recognition of falsity is a different estimand. The response anchors also measure different constructs, so a higher mean sharing score than mean accuracy score does not identify that overlap. As an illustrative calculation, even if 40% would share and 55% would recognize a headline as false, the two marginals allow an overlap from 0% to 40%. Figure 4's outcome-specific standardization adds a scale consideration because its two discernment scores use different denominators.
- **Counterargument:** Both arms received headlines sampled from the same pool, every plotted standardized gap is positive, and the raw gaps in Figure 5b also appear positive. These results support the descriptive contrast, and prior work supplies independent motivation for the within-person account. The present contrast still supplies no joint distribution under comparable definitions of sharing and recognition.
- **Suggested remedy:** Describe the contrast as a difference between outcomes elicited in separate randomized arms. Qualify the individual-level interpretation and the resulting claim about the sufficiency of skills training.
- **Source (manuscript, p. 5):** “This suggests that people sometimes share false headlines that they would be able to identify as inaccurate if asked to evaluate the headline’s veracity”
- **Source (manuscript, p. 6):** “Standardized discernment (mean value for true minus mean value for false; z-scored within outcome type)”
- **Source (manuscript, p. 8):** “In all countries, we found (at least some) evidence that people share news they would be able to identify as false if asked.”
- **Source (manuscript, p. 5):** “Most importantly, people in the Sharing condition indicated an intention to share false headlines to a greater degree than people in the Accuracy condition believed the false head- lines to be accurate”
- **Source (manuscript, p. 8):** “In all countries, we found (at least some) evidence that people share news they would be able to identify as false if asked. An important implication of this disconnect between accuracy and sharing is that education campaigns and media literacy training aimed at improving the ability to identify falsehoods—although certainly positive—are unlikely to be sufficient on their own”

## X-05 (major)

- **Blinding status:** outcome-blind
- **Concern:** The two intervention-versus-baseline estimates do not supply the registered head-to-head test that would establish the precision of the prompt's apparent advantage over tips.
- **Reasoning:** The registration specifies pooling the within-country contrast b6−b7. The main text reports separate pooled estimates of .171 and .076 for the shared-baseline comparisons, a point-estimate ratio of 2.25. Using SE=|b/z|, the illustrative normal CI for their difference is [.014,.176] if independent and [−.012,.202] at correlation −1. Neither assumption recovers the actual covariance, and separately weighted meta-analyses need not estimate the same contrast as pooling the direct within-country differences. The distinction matters for the inference that participants rated the objectively less effective intervention more helpful.
- **Counterargument:** The randomized head-to-head contrast is estimable. The shared control plausibly produces positive covariance, and the reported point estimates genuinely favor the prompt. The main text can support a descriptive comparison while the precision of the registered contrast remains unavailable.
- **Suggested remedy:** Report the pooled registered contrast, its scale, and its confidence interval. Describe the ratio as a comparison of point estimates unless its uncertainty is estimated.
- **Source (supplement, p. 3):** “To answer this question, we will conduct a random-effects meta-analysis on the net coefficient (b6-b7).”
- **Source (manuscript, p. 5):** “the prompt was on average twice as effective as the tips”
- **Source (manuscript, p. 5):** “meta-analytic estimate, b = 0.171, z = 4.606, P < 0.001, CI 0.098 to 0.244”
- **Source (manuscript, p. 5):** “b = 0.076, z = 4.302, P < 0.001, CI 0.041 to 0.110”

## X-06 (major)

- **Blinding status:** outcome-blind
- **Concern:** The randomization identifies the effect of the prompt procedure on sharing intentions. It does not establish that redirecting attention, as distinct from changing deliberation or the perceived norm for responding, produced that effect.
- **Reasoning:** The prompt changes the initial task and invokes accuracy in the same manipulation. The control arm omits that task, and the separate Accuracy arm measures headline perceptions rather than an intervening change in attention among those assigned to sharing. Stronger effects for low-rated headlines are compatible with several processes that yield the same discernment contrast. This limits the claim that the result demonstrates necessary boundary conditions for the proposed mechanism.
- **Counterargument:** The prompt provided no information about the COVID-19 headlines, and it was introduced subtly. The previously cited field experiment independently supports a behavioral effect of a related prompt. Those features favor the proposed explanation over direct provision of factual information, while they leave the psychological pathway unsettled in this experiment.
- **Suggested remedy:** Present the attention mechanism and its proposed boundary conditions as interpretations consistent with the results. Reserve claims that distinguish mechanisms for comparisons or process measures that can do so.
- **Source (manuscript, p. 5):** “participants randomly assigned to the Prompt condition began the task by being prompted to rate the accuracy of a single non-COVID-related news headline.”
- **Source (manuscript, p. 5):** “These results also demonstrate the bound- ary conditions of the accuracy prompt approach”
- **Source (manuscript, p. 5):** “T ogether, these results support the hypothesized mechanism whereby the prompt improves sharing quality by shifting attention to accuracy.”
- **Source (manuscript, p. 5):** “These results also demonstrate the bound- ary conditions of the accuracy prompt approach: Shifting attention to accuracy will only reduce the sharing of misinformation in so much as”
- **Source (supplement, p. 31):** “and for Tips (meta-analytic estimate, r=0.307, z=7.57, p<0.001; Fig S14b)”

## X-07 (major)

- **Blinding status:** outcome-blind
- **Concern:** Higher baseline susceptibility does not establish who benefits most from either intervention.
- **Reasoning:** The risk associations use predictor-by-veracity interactions in the Accuracy arm. Benefit requires a predictor-by-veracity-by-treatment contrast in the sharing arms. People with lower baseline discernment may have more room to improve, may be harder to reach, or may improve by the same amount. The manuscript's treatment moderator analyses do not establish preferential benefit among the high-risk groups identified by the correlational analysis.
- **Counterargument:** The predictors can help identify groups with lower measured truth discernment, and an intervention with equal effects could still be valuable to groups at greater risk. That policy rationale concerns need and leaves the ranking of treatment benefits unresolved.
- **Suggested remedy:** Separate the conclusion about who shows lower discernment from the conclusion about who responds to each intervention.
- **Source (manuscript, p. 8):** “They also help identify individuals who are most at risk of falling prey to misinformation, and thus would benefit most from anti-misinformation interventions.”
- **Source (manuscript, p. 5):** “we find little evidence of any individual differences that robustly mod- erate the treatment effect”
- **Source (manuscript, p. 5):** “the Tips effect was not significantly moderated by any of the individual differences we considered”

## X-08 (major)

- **Blinding status:** outcome-blind
- **Concern:** The country-level moderator models do not show how they account for residual country-to-country variation in the slopes being explained.
- **Reasoning:** Country-level predictors vary across at most 16 units. Participant random slopes allow individual deviations inside countries, while headline random effects account for shared items. A residual country-specific treatment-by-veracity or predictor-by-veracity slope is a separate source of dependence. If the reported specification omits it, ratings within one country provide repeated information about that country's effect, and the moderator SEs can be too small. The demonstrated heterogeneity in the prompt effect makes this consequential for the country explanations.
- **Counterargument:** The caption's abbreviated reference to subjects nested within countries may conceal a country term, and the analyses are explicitly exploratory. A country intercept alone would still leave unexplained country variation in the focal slopes. The supplied description is insufficient to establish the fitted covariance structure or degrees of freedom.
- **Suggested remedy:** Give the random-effects formula and the inference method. Check the findings with country-varying focal slopes or a country-level meta-regression with small-sample inference.
- **Source (supplement):** “with random intercepts and slopes for both subject nested within country, and crossed with headline”
- **Source (supplement, p. 21):** “We run a multi-level model for each pair of individual-level variable and country-level variable (restricting to the Accuracy condition)”
- **Source (manuscript, p. 5):** “There was significant variation across countries in the magnitude of this effect (χ2 = 58.57, P < 0.001;”

## X-09 (major)

- **Blinding status:** outcome-blind
- **Concern:** The country-by-country analyses and subsequent pooling leave shared-headline dependence unresolved for inference that extends beyond the supplied stimulus pool.
- **Reasoning:** Two-way clustering within each country handles dependence among ratings of the same headline there. It does not estimate covariance of the country coefficients induced by common headline-specific treatment effects or predictor slopes. The item meta-analysis likewise reuses the same 45 headlines across countries. Conditional inference for the fixed headlines can reasonably use independent samples of participants across countries. Inference that also averages over other headlines needs the shared item contribution, which cannot be averaged away by adding countries exposed to the same pool. For the headline correlations, overlapping participants across items also leave the nominal Pearson or meta-analytic uncertainty conditional on the estimated item means.
- **Counterargument:** The authors identify the specific headline pool as a limitation and account for headline clustering at the first stage. The positive average contrasts may be robust when treating the items as fixed, and some pooled supplementary models cross participants with headlines. Those models do not document that shared item slopes and their uncertainty are incorporated in the central pooled analyses.
- **Suggested remedy:** State the conditioning set for the pooled CIs. For claims about other headlines, use a joint model or joint resampling with shared headlines and whole participants, and show the corresponding uncertainty.
- **Source (manuscript, p. 3):** “using two-way robust standard errors clustered on subject and headline.”
- **Source (manuscript, p. 9):** “we focused on misinformation about COVID-19 and examined a specific set of 45 headlines.”
- **Source (supplement, p. 31):** “We then meta-analyzed these two correlation coefficients across countries”
- **Source (manuscript, p. 3):** “We then determine the overall association, and the extent of variation across countries, using a random-effects meta-analysis.”
- **Source (manuscript, p. 8):** “suggest that a common psychology may underlie susceptibility to COVID-19 misinformation across cultural contexts”

## X-10 (major)

- **Blinding status:** outcome-blind
- **Concern:** The reported Gini interaction has the opposite direction from the claim that greater inequality strengthens the negative association with individual responsibility.
- **Reasoning:** Table S6C prints a positive three-way interaction of .006 alongside a negative baseline association. With increasing World Bank Gini and the manuscript's reported orientation of individual responsibility, a positive modifier makes the association less negative as inequality increases.
- **Counterargument:** A reverse-coded Gini or predictor, or a transcription error in the table, could reconcile the result. The supplement cites the standard increasing Gini index, and the negative lower-order individual-responsibility coefficient agrees with the main description.
- **Suggested remedy:** Verify the coding and sign of the three-way interaction and report the implied simple slopes at low and high inequality.
- **Source (manuscript, p. 4):** “Support for individual responsibility over government support was more strongly negatively related to truth discernment in countries with more economic inequality.”
- **Source (supplement, p. 22):** “Table S6C. 3-way interactions between veracity, individual differences, and country -specific variables (Accuracy condition only).”
- **Source (supplement, p. 7):** “WVS108 Government should take more responsibility to ensure that everyone is provided for (1) 2 (2) 3 (3) 4 (4) 5 (5) 6 (6) 7 (7) 8 (8) 9 (9) People should take more responsibility to provide for themselves (10)”
- **Source (supplement, p. 21):** “economic inequality68 (Gini coefficient; the World Bank)”
