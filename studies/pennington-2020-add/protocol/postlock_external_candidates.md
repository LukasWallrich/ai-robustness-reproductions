# Post-lock external candidates

Ideas from the paper-only external review whose generating or verifying stage may have inspected the study's released code, data, supplement, or (in blind-to-prior mode) prior published critiques. Forbidden from Step 2 pre-lock planning packets; reviewed post-lock in Step 4A as data-aware Tier 2 diagnostic candidates only (never promoted to Tier 1).

The review is partial: some stages did not finish, so a missing topic is not a clean one. 10 candidate(s) routed for Step 4A post-lock diagnostic review.

## PX-01 (major)

- **Blinding status:** data-aware
- **Routing reason:** study_map was clean (0 OSF/SI/post-2020 calls), but review-design (seq 18) fetched https://osf.io/46sn8/files/ (Internal Error) and verification-design-1 (seq 38-44) opened https://api.osf.io/v2/nodes/46sn8/files/osfstorage/ (retrieving the OSF folder listing including Analysis Data [aggregate], S1, and S2), inspected S1 folder 5df364e95eb0bc000c731655 (retrieving S1 File_Deviations from pre-registration.docx / u7fdh), followed download redirects to files.osf.io/Oracle Cloud, and attempted mfr.osf.io/render and osf.io/u7fdh/.
- **Concern:** The beverage-block contrast does not isolate alcohol-relatedness from the discriminability, familiarity, or appeal of the four specific images, or from interference by the competing image.
- **Reasoning:** Reversing the target within each pair changes which bottle participants search for and which bottle serves as the tilted distractor. For example, the illustrated green bottles have visibly different contours and labels. An easier-to-reject tilted lemonade distractor could speed beer search without beer itself attracting attention. The two fixed beer–lemonade and wine–cola pairs also leave open whether the category average is driven by one pair. An overall advantage could reflect visual discriminability, while its association with AUDIT could separately reflect differences in brand experience or relative beverage appeal.
- **Counterargument:** Both comparison beverages are appetitive, the pairs were matched on dominant colour, luminosity, context, and coarse familiarity ratings, and target locations were matched. These controls make the observed contrast more informative than a comparison with office objects. The authors also identify learned familiarity as a plausible account and suggest a preference-based follow-up. Those safeguards and qualifications still leave the conclusion's attribution to substance-relatedness unequivocal where the design admits several explanations.
- **Suggested remedy:** Report the two within-pair contrasts and their AUDIT associations, then qualify the conclusion as a contrast for the tested images. A design that separately varies target and distractor category across more exemplars would be needed to retain the stronger attribution.
- **Source (manuscript, p. 8):** “alcoholic and non-alcoholic stimuli that were equivalent in terms of their dominant colour and luminosity.”
- **Source (manuscript, p. 8):** “These instructions wer e reversed for the non- alcohol target trials.”
- **Source (manuscript, p. 30):** “Figure 1. Experimental stimuli.”
- **Source (manuscript, p. 14):** “The second suggests that visual search efficiency is enhanced through prior experience with, and knowledge of, target stimuli.”
- **Source (manuscript, p. 17):** “it is paramount that researchers employ matched alcoholic and non- alcoholic stimuli if we are to conclude unequivocally that AB is driven by ‘substance-relatedness’.”
- **Source (manuscript, p. 8):** “or a red wine bottle amongst an array of red”

## PX-02 (major)

- **Blinding status:** data-aware
- **Routing reason:** study_map was clean, but review-design (seq 18) fetched https://osf.io/46sn8/files/ and verification-design-1 (seq 38-44) opened https://api.osf.io/v2/nodes/46sn8/files/osfstorage/ and S1 folder 5df364e95eb0bc000c731655 (retrieving the OSF folder listing and S1 File_Deviations from pre-registration.docx / u7fdh) and followed download/render URLs for u7fdh.
- **Concern:** The reported AUDIT association is with a score pooled across finding a target and declaring it absent. That association does not establish that higher AUDIT scores predict faster detection of a present alcoholic target.
- **Reasoning:** The two trial types require different decisions and mouse responses. An absent-trial advantage can arise from how quickly participants terminate search or commit to an absent response. From the printed Table 2 means, the alcohol-block advantage is about 0.19 seconds for present trials and 0.12 seconds for absent trials. As an illustrative counterexample, with equal weighting and the same participants, a positive pooled AUDIT slope could arise from a zero present-trial slope and an absent-trial slope twice as large as the pooled slope. The pooled regression cannot distinguish that case from an association driven by detection.
- **Counterargument:** The preregistration supports the overall difference score, and the reported simple contrasts support a mean advantage on present trials as well as absent trials. The inconclusive Target × Presence interaction concerns mean differences across presence conditions. It does not establish that the AUDIT slope is the same across those conditions.
- **Suggested remedy:** Label the reported association as an association with the pooled block score. To retain the detection-specific claim, report the AUDIT association for correct present trials and its uncertainty, alongside the corresponding absent-trial association.
- **Source (manuscript, p. 2):** “Participants were significantly quicker to detect alcoholic relative to non -alcoholic appetitive targets (p < .001, dz = .41), which was predicted positively by AUDIT scores”
- **Source (manuscript, p. 8):** “when it was present, and clicking anywhere within the black background surrounding the array when it was absent.”
- **Source (manuscript, p. 11):** “response times were quicker for both present and absent alcoholic relative to non-alcoholic stimuli (ps < .01)”
- **Source (manuscript, p. 27):** “Descriptive statistics for RT on the VCS task as a function of Target and Presence.”
- **Source (preregistration, p. 1):** “A mean difference score will also be computed by subtracting alcoholic stimuli RT from non-alcoholic stimuli RT.”
- **Source (manuscript, p. 2):** “dz = .41), which was predicted positively by AUDIT scores”
- **Source (manuscript, p. 10):** “difference score was calculated by subtracting RT to alcoholic stimuli from non- alcoholic”
- **Source (manuscript, p. 8):** “when it was present, and clicking anywhere within the black background surrounding the array”
- **Source (manuscript, p. 11):** “response times were quicker for both”

## PX-03 (major)

- **Blinding status:** data-aware
- **Routing reason:** study_map was clean, but review-design (seq 18) fetched https://osf.io/46sn8/files/ and verification-design-1 (seq 38-44) opened https://api.osf.io/v2/nodes/46sn8/files/osfstorage/ and S1 folder 5df364e95eb0bc000c731655 (retrieving the OSF folder listing and S1 File_Deviations from pre-registration.docx / u7fdh) and followed download/render URLs for u7fdh (specifically querying counterbalancing/block order in S1).
- **Concern:** The reported counterbalancing leaves it unclear whether alcohol and non-alcohol blocks had comparable positions and preceding blocks, which matters for separating the category contrast from practice and carry-over.
- **Reasoning:** Each beverage occupied a separate block with a constant search goal. The report specifies counterbalancing of the first category but gives neither the full sequences nor the numbers analysed per sequence. As an illustrative counterexample, allocating equally to N–N–A–A and A–N–N–A balances the starting category yet puts A, on average, in period 3 and N in period 2. A linear 0.15-second practice improvement per period would create a 0.15-second apparent alcohol advantage even with identical category effects. The sequences and practice rate are hypothetical. Within-block randomisation of presence and matching target positions cannot resolve this block-level question.
- **Counterargument:** The procedure describes the blocks as counterbalanced and may refer to a full schedule that makes category and beverage identity comparable across positions. The report gives no evidence that the illustrative imbalance occurred. Even when the initial allocation was balanced, performance-based participant exclusions could have changed the balance in the analysed sample.
- **Suggested remedy:** Give the four-block sequences, how they were assigned, and the numbers analysed per sequence. If the resulting allocation leaves category tied to period or previous block, report a period- or sequence-sensitive contrast where estimable and qualify any unresolved carry-over.
- **Source (manuscript, p. 8):** “The same trial type was presented throughout each block, defined by the target -distractor combination (wine, beer, cola, lemonade).”
- **Source (manuscript, p. 9):** “To control for order effects, the task was counterbalanced so that each participant started on a block of alcoholic or non-alcoholic target trials.”
- **Source (manuscript, p. 10):** “the questionnaires were counterbalanced between participants, however.”
- **Source (manuscript, p. 9):** “To control for order effects, the task was counterbalanced so that each participant started”
- **Source (manuscript, p. 8):** “trial type was presented throughout each block, defined by the target -distractor combination”
- **Source (manuscript, p. 10):** “blocks of the V CS task (alcohol or non- alcohol target blocks) and the questionnaires were”

## PX-04 (major)

- **Blinding status:** data-aware
- **Routing reason:** study_map was clean, but review-design (seq 18) fetched https://osf.io/46sn8/files/ and verification-design-1 (seq 38-44) opened https://api.osf.io/v2/nodes/46sn8/files/osfstorage/ and S1 folder 5df364e95eb0bc000c731655 (retrieving the OSF folder listing and S1 File_Deviations from pre-registration.docx / u7fdh) and followed download/render URLs for u7fdh.
- **Concern:** The difference between the two visual-search studies cannot establish that heavier drinking explains their discrepant results.
- **Reasoning:** The cohorts differed in AUDIT scores, but cohort also changed with the drink images, competing distractors, and response procedure. The earlier paper shows that its focal alcohol-versus-appetitive comparison was made with a non-appetitive distractor and reports that adding AUDIT as a covariate did not change that comparison. The current within-sample AUDIT slope provides evidence of an association in the present task, but it does not partition the cross-study difference into participant and procedure effects. The current sample's overall contrast is also not a comparison of heavier and lighter drinkers tested under the same conditions.
- **Counterargument:** The current paper explicitly names the distractor difference and calls for a direct heavier-versus-lighter comparison. The positive AUDIT association and research using other paradigms make drinking history a plausible explanation. Those premises support presenting it as one explanation, while the statement that it is likely to explain the cross-study difference is stronger than the comparison can establish.
- **Suggested remedy:** Present the cohort and task differences as competing explanations. Describe the positive within-sample association separately from any explanation of the difference between studies.
- **Source (manuscript, p. 15):** “our previous design included a second control condition of non- appetitive stimuli (cleaning detergent)”
- **Source (manuscript, p. 15):** “so it is likely that these contrasting results reflect heterogeneity in participants’ alcohol consumption and drink-related behaviours.”
- **Source (manuscript, p. 15):** “Future research could investigate this by using our VCS task to compare alcohol-related AB between heavy and light drinkers”
- **Source (manuscript, p. 15):** “second control condition of non- appetitive stimuli (cleaning detergent)”
- **Source (manuscript, p. 15):** “that these contrasting results reflect heterogeneity in participants’ alcohol consumption and”
- **Source (manuscript, p. 15):** “Future research could investigate this by using our VCS task to”

## PX-05 (major)

- **Blinding status:** data-aware
- **Routing reason:** study_map was clean, but generating stage review-measurement searched OSF 46sn8 ('"46sn8" OSF storage supporting information', seq 15), ran curl on https://api.osf.io/v2/nodes/46sn8/files/osfstorage/ (seq 22, failed), searched Wiley SI ('"add14997-sup" "File S1"', seq 30), and searched Bollen et al. 2022 (seq 21, PubMed snippet returned in seq 19); verifying stage verification-measurement-1 fetched https://osf.io/46sn8/ (seq 38, SPA stub), and sibling verifier verification-measurement-2 (seq 18-25) inspected api.osf.io/v2/nodes/46sn8/files/osfstorage/ and downloaded raw binary S1 (u7fdh) from Oracle Cloud.
- **Concern:** The reported trial layout and scoring descriptions do not uniquely specify the reaction-time scores used in the ANOVA and regressions.
- **Reasoning:** The reported design implies 128 trials, 16 present trials per beverage, and 32 nominal trials per Target-by-Presence cell after combining two beverages. Eight target appearances in each of four rows would instead imply 32 present trials for each named beverage if 'each target' is literal. After retaining correct responses, pooling trials and giving equal weight to beverage or Presence means can yield different scores. In a coded illustration with alcohol block means of 2.0 and 2.8 seconds from 16 valid trials each and non-alcohol block means of 2.2 and 2.9 seconds from 16 and 8 trials, the equal-block contrast is 0.15 seconds and the pooled-trial contrast is 0.033 seconds. The example illustrates weighting under unequal valid counts. The manuscript also does not identify whether the two winsorised observations were condition means or already-formed contrasts, which changes the regression outcome.
- **Counterargument:** Eight appearances per row is consistent with the design if 'each target' means each pooled category. The preregistration gives the contrast direction, and high aggregate accuracy in the analysed sample could make two aggregation rules yield similar estimates. Aggregate accuracy does not settle whether particular participants had unbalanced cell counts or which score was winsorised.
- **Suggested remedy:** State the presented counts and location balance per beverage, define how correct trials are averaged across beverages and Presence levels, give the minimum valid-trial requirement for a computable cell, and identify the variables and stage to which winsorisation was applied. State whether the regression and Figure 2 use the same contrast as the ANOVA marginal comparison.
- **Source (manuscript, p. 8):** “there were four blocks of 32 trials.”
- **Source (manuscript, p. 8):** “with the target present on 50% of trials.”
- **Source (manuscript, p. 9):** “each target appeared eight times in each row”
- **Source (manuscript, p. 8):** “(RT) in seconds for correct responses, collapsed across the two alcoholic (wine and beer) and non-alcoholic target blocks (lemonade and cola).”
- **Source (manuscript, p. 11):** “Data from two participants on the VCS task were beyond 3 standard deviations of the sample mean and were replaced with the next lowest or highest score in the dataset”
- **Source (manuscript, p. 8):** “the target present on 50% of trials.”
- **Source (manuscript, p. 9):** “each target appeared eight times in each”
- **Source (manuscript, p. 26):** “Note: Each factor combination (e.g., Alcoholic-Present) consists of 32-items.”
- **Source (manuscript, p. 11):** “Data from two participants on the VCS task were beyond 3 standard deviations of the”
- **Source (preregistration, p. 1):** “collapsing the beer and wine target trials into an alcoholic stimuli variable”

## PX-06 (major)

- **Blinding status:** data-aware
- **Routing reason:** study_map was clean, but generating stage review-measurement searched OSF 46sn8 (seq 15), attempted curl on api.osf.io/v2/nodes/46sn8/files/osfstorage/ (seq 22), searched Wiley SI '"add14997-sup" "File S1"' (seq 30), and searched Bollen et al. 2022 (seq 19/21); verifying stage verification-measurement-2 (seq 18-25) opened https://osf.io/46sn8/, inspected api.osf.io/v2/nodes/46sn8/files/osfstorage/ and S1 folder 5df364e95eb0bc000c731655 (exposing S1 File_Deviations from pre-registration.docx / u7fdh), attempted curl download, and fetched the Oracle Cloud signed URL for u7fdh (raw binary DOCX unreadable by WebFetch).
- **Concern:** The reported four-subscale drinking-motives analysis tests a different hypothesis from the preregistered composite and has an ambiguous score unit.
- **Reasoning:** The short form has three 1–5 items for each of four motives. A three-item mean ranges from 1 to 5, while its sum ranges from 3 to 15. With complete identical items, switching between those units changes unstandardised coefficients but leaves standardised estimates and tests intact. Switching from an equal-weight 12-item mean to four separate predictors changes the estimand. For example, complete subscale profiles with mean scores of 5, 1, 1, 1 and 1, 5, 1, 1 both yield a preregistered mean of 2.0. The fitted four-predictor model can distinguish the two profiles. A joint four-degree-of-freedom test does not answer the planned directional test of one composite.
- **Counterargument:** The manuscript discloses the change, and the original validation supports four distinct motive dimensions. That is a substantive reason to prefer subscales. File S1 could already give the planned composite result or further scoring details, but was inaccessible. The validated factor structure does not by itself establish how scores were coded for this analysis.
- **Suggested remedy:** Specify whether each predictor was a sum or mean, its item set, and the rule for missing items. Give the preregistered composite result if already available, or state that the reported subscale model leaves the preregistered composite hypothesis unanswered.
- **Source (preregistration, p. 2):** “A mean score will be computed for all 12-items, in line with scoring procedures.”
- **Source (manuscript, p. 10):** “The mean frequency for each motive was calculated separately with a possible range of 3-15.”
- **Source (manuscript, p. 11):** “as a deviation from the pre -registration, the regression analysis entered the four sub-scales of the DMQ-R-SF separately (see File S1).”
- **Source (preregistration, p. 2):** “score will be computed for all 12-items, in line with scoring procedures.”
- **Source (preregistration, p. 1):** “Drinking motives – as measured through self-report DMQ scores – will positively predict alcohol-related attentional bias.”
- **Source (manuscript, p. 10):** “The mean frequency for each motive was calculated”
- **Source (manuscript, p. 10):** “separately with a possible range of 3-15.”
- **Source (manuscript, p. 11):** “analysis entered the four sub-scales of the DMQ-R-SF separately (see File S1).”

## PX-07 (major)

- **Blinding status:** data-aware
- **Routing reason:** study_map and review-statistical_inference were clean (0 OSF/SI/post-2020 critique calls), but verifying stage verification-statistical_inference-1 opened https://osf.io/46sn8/ (seq 33, returning SPA stub 'OSF.'), and module verifying stage verification-statistical_inference-2 (seq 17-23) opened api.osf.io/v2/nodes/46sn8/files/osfstorage/, inspected S1 folder 5df364e95eb0bc000c731655 (S1 File_Deviations from pre-registration.docx / u7fdh), and fetched the raw binary DOCX from Oracle Cloud.
- **Concern:** The headline test estimates a response-time advantage across target-present and target-absent trials, while the manuscript uses it to quantify faster detection of targets that were present.
- **Reasoning:** The within-participant Target main effect answers the broad preregistered question about alcoholic versus non-alcoholic blocks. On absent trials, however, the response is a rejection. Table 2 implies a 190 ms advantage on present trials and a 120 ms advantage on absent trials, a difference of approximately 70 ms between the two contrasts. The reported main-effect statistic and interval apply to their average. The simple-effect thresholds support the direction of the present-trial claim, but they leave its precision and the degree of moderation by target presence unclear.
- **Counterargument:** The authors do report that both simple comparisons reached p < .01 and explicitly call the interaction inconclusive. The concern is the assignment of the marginal effect size to target detection in the abstract and the lack of an interval for the contrast that directly answers that claim.
- **Suggested remedy:** Report the paired present-trial contrast with its confidence interval, and report the Target × Presence estimate, interval and test. Label the ANOVA main effect as the average block contrast.
- **Source (manuscript, p. 5):** “indexed by faster reaction times to detect the presence of alcoholic targets.”
- **Source (manuscript, p. 11):** “The two-way interaction between Target and Presence was inconclusive (p > .05) and mirrored the main effects; response times were quicker for both present and absent alcoholic relative to non-alcoholic stimuli (ps < .01)”
- **Source (manuscript, p. 27):** “Descriptive statistics for RT on the VCS task as a function of Target and Presence.”
- **Source (manuscript, p. 5):** “alcohol, indexed by faster reaction times to detect the presence of alcoholic targets.”
- **Source (manuscript, p. 2):** “significantly quicker to detect alcoholic relative to non -alcoholic appetitive targets (p < .001,”
- **Source (manuscript, p. 11):** “inconclusive (p > .05) and mirrored the main effects; response times were quicker for both”
- **Source (manuscript, p. 11):** “present and absent alcoholic relative to non-alcoholic stimuli (ps < .01)”
- **Source (manuscript, p. 8):** “when it was present, and clicking anywhere within the black background surrounding the array”

## PX-08 (major)

- **Blinding status:** data-aware
- **Routing reason:** study_map and review-statistical_inference were clean, but verifying stage verification-statistical_inference-1 directly opened https://osf.io/46sn8/ (seq 33, specifically querying File S2, Cocron comparisons, and the 69% figure; returned SPA stub 'OSF.'), and module verifying stage verification-statistical_inference-2 (seq 17-23) inspected api.osf.io/v2/nodes/46sn8/files/osfstorage/ and fetched raw binary S1 (u7fdh) from Oracle Cloud.
- **Concern:** The claim that the VCS significantly outperformed 69% of earlier studies cannot be reproduced from the supplied report, and the published comparators include a coefficient that the named comparison procedure does not directly support.
- **Reasoning:** The named Cocron procedure compares Cronbach's α. Jones et al. explicitly report McDonald's ω for internal consistency of visual-probe bias scores. If those published ω values were entered directly, the α comparison would lack its stated sampling basis. The supplied manuscript also leaves unresolved how the numerator and denominator were defined, which correct-response trials or participants contributed to each VCS estimate, and how repeated comparisons involving the same VCS estimates or multiple estimates from one earlier sample were counted.
- **Counterargument:** File S2 may document a re-estimation of α, a defensible comparison method, and the underlying decisions and counts. The manuscript's OSF link did not resolve in the available public web fetches. The calculation itself therefore remains unresolved.
- **Suggested remedy:** Provide the matched coefficients, sample sizes, item counts, dependence and multiplicity handling, and the tally behind 69%. Use a procedure appropriate to the coefficient compared and qualify the superiority claim if a commensurate comparison cannot be made.
- **Source (manuscript, p. 11):** “Using the Cocron application (66), we performed statistical comparisons between these estimates of internal reliability and those reported in previous research using the visual probe and addiction Stroop tasks (21,23; see File S2). This revealed that our VCS task significantly outperformed 69% of these former studies.”
- **Source (manuscript, p. 11):** “application (66), we performed statistical comparisons between these estimates of internal”
- **Source (manuscript, p. 11):** “tasks (21,23; see File S2). This revealed that our VCS task significantly outperformed 69% of”
- **Source (manuscript, p. 25):** “comparison of Cronbach’s alpha coefficients.”

## PX-09 (major)

- **Blinding status:** data-aware
- **Routing reason:** study_map and review-statistical_inference were clean, but verifying stage verification-statistical_inference-2 (seq 17-23) opened https://osf.io/46sn8/, inspected https://api.osf.io/v2/nodes/46sn8/files/osfstorage/ and S1 folder 5df364e95eb0bc000c731655 (retrieving OSF folder tree and S1 File_Deviations from pre-registration.docx / u7fdh), followed download redirects to Oracle Cloud (fetching raw binary DOCX, unreadable), and attempted curl download of u7fdh (sandbox-blocked).
- **Concern:** The abstract and results understate the AUDIT variance explained by about a factor of 100, and the plotted R² and printed F differ slightly beyond rounding for the same fit.
- **Reasoning:** For a one-predictor OLS regression with an intercept, F(1,97) = 6.47 gives R² = 6.47/(6.47+97) = .06253, or 6.253%, and p = .01255. The rendered Figure 2 prints R² = 0.0621, or 6.21%, corresponding to F(1,97) = 6.423. The two estimates agree substantively, but displayed rounding alone cannot account for their exact difference. Both estimates are inconsistent with .06%.
- **Counterargument:** The percent sign plausibly reflects a transcription error. The smaller mismatch could reflect a separate plotting fit or a difference in processing the two winsorised observations. Neither difference changes the direction or the rounded p-value of the association.
- **Suggested remedy:** Report either the proportion or the corresponding percentage consistently and reconcile the plotted and tested models or explain their differing inputs.
- **Source (manuscript, p. 12):** “β = .25; F[1, 97] = 6.47, p = .013, R2 = .06%”
- **Source (manuscript):** “p = .013, R2 = .06%”
- **Source (manuscript, p. 31):** “R² = 0.0621”
- **Source (manuscript, p. 2):** “which was predicted positively by AUDIT scores ( p = .013, R2 = .06%)”

## PX-10 (major)

- **Blinding status:** data-aware
- **Routing reason:** study_map and review-statistical_inference were clean, but verifying stage verification-statistical_inference-2 (seq 17-23) opened https://osf.io/46sn8/, inspected https://api.osf.io/v2/nodes/46sn8/files/osfstorage/ and S1 folder 5df364e95eb0bc000c731655 (retrieving OSF folder tree and S1 File_Deviations from pre-registration.docx / u7fdh), followed download redirects to Oracle Cloud (fetching raw binary DOCX, unreadable), and attempted curl download of u7fdh.
- **Concern:** The Step 2 and Step 3 entries labelled ΔR² do not agree with their corresponding nested-model probabilities, distorting the reported incremental contributions of craving and motives.
- **Reasoning:** At N = 99, assuming the reported p-values are for adding one predictor to Step 2 and four to Step 3, inversion of the F distributions with denominator df 96 and 92 gives F = 1.221 and 1.889. Starting with the Step 1 R² of .06253 gives increments of .01177 and .07026, full R² of .07430 and .14456, and adjusted full R² of .05501 and .08877. The latter round to the printed .06 and .09. Thus the column summaries plausibly pair change-test p-values with adjusted cumulative R² under the wrong heading.
- **Counterargument:** The p-values and the reconstructed magnitudes are compatible with a labelling error and a correctly calculated nested analysis. The reconstructed motive increment remains an uncertain estimate despite adding about seven percentage points in sample.
- **Suggested remedy:** Report full R², adjusted R², actual ΔR² and the change F with degrees of freedom under distinct labels.
- **Source (manuscript, p. 12):** “β = .25; F[1, 97] = 6.47, p = .013”
- **Source (manuscript, p. 28):** “Alcohol consumption, subjective craving and drinking motives regressed on alcohol-related AB.”
- **Source (manuscript, p. 12):** “significantly for additional variance (ps > .05)”
