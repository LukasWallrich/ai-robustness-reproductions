# Claims: Pennington et al. (2020), "Where's the wine? Heavy social drinkers show attentional bias towards alcohol in a visual conjunction search task" (Addiction)

Source: accepted manuscript (`intake/paper.pdf`, 31 pages; page numbers below are the PDF page numbers, which match the printed manuscript page numbers) and AsPredicted #17720 (`intake/preregistration.pdf`, 2 pages).

## Decisions to review

- **Three focal claims.** The title, abstract findings and conclusions carry three headline claims: the alcohol attentional-bias (AB) effect (C1), its prediction by AUDIT scores (C2) and the task's internal reliability (C3). C3 is the abstract's and conclusion's main methodological claim ("highly reliable method"), so it is focal even though it is not a preregistered hypothesis.
- **Null result for craving and drinking motives is secondary (SC1), not focal.** It is the other half of preregistered Hypothesis 2 and is stated in the discussion, but the abstract's Findings report only the AUDIT result. A planner could elevate SC1 to a focal claim; its values (Table 3, Steps 2 and 3) are not in `targets.yaml`.
- **Sample-size and row-flow counts are filed under C1** (the `claim` field takes one ID), but they apply equally to C2 and C3.

## Focal claims

### C1: Social drinkers detect alcoholic targets faster than matched non-alcoholic appetitive targets

- **Quotes.**
  - Title (p. 1): "Where's the wine? Heavy social drinkers show attentional bias towards alcohol in a visual conjunction search task."
  - Abstract, Findings (p. 2): "Participants were significantly quicker to detect alcoholic relative to non-alcoholic appetitive targets (p < .001, dz = .41)"
  - Abstract, Conclusions (p. 2): "shows that heavy social drinkers prioritise alcoholic cues in their immediate environment."
  - Results (p. 11): "In line with predictions, there was a significant main effect of Target (F[1, 98] = 18.00, p < .001, ηp2 = .16), with participants quicker to identify alcoholic relative to non-alcoholic targets (2.53 [±.50] vs. 2.68 [±.60] sec; CIdiff = [-.23, -.08]; p < .001, dz = .41)."
  - Results (pp. 11–12): "The two-way interaction between Target and Presence was inconclusive (p > .05) and mirrored the main effects; response times were quicker for both present and absent alcoholic relative to non-alcoholic stimuli (ps < .01) ... One-sample t-tests on all dependent variables indicative of AB differed significantly from zero (ps < .001)."
  - Discussion (p. 14): "Consistent with this, our sample of heavy social drinkers were quicker to detect the presence of alcoholic appetitive cues in an array of alcoholic and non-alcoholic distractors."
- **Plain-language claim.** On average, these drinkers took less time to correctly find (or correctly rule out) an alcoholic target bottle than a matched soft-drink target bottle in the same kind of search display, which the authors read as attentional bias towards alcohol.
- **Estimand.** Within-person mean difference in correct-response reaction time (RT, seconds): mean RT on non-alcoholic target blocks (lemonade, cola) minus mean RT on alcoholic target blocks (beer, wine), averaged over target-present and target-absent trials; tested as the Target main effect in a 2 (Target) × 2 (Presence) repeated-measures ANOVA, with a paired comparison of the Target marginal means (CIdiff, dz).
- **Population.** Students recruited for course credit (preregistration p. 2: SONA pool), aged 18–45, who drink alcohol (AUDIT > 0) and achieved at least 50% task accuracy; analysed N = 99 of 129 collected (p. 7). Described as "predominantly ... heavy social drinkers" (mean AUDIT reported; 81.8% above the harmful-use threshold, AUDIT > 8; p. 7).
- **Design.** Laboratory, fully within-participant 2 (Target: alcoholic vs non-alcoholic) × 2 (Presence: present vs absent) design (p. 6). Four blocks of 32 trials, one per target-distractor combination (wine, beer, cola, lemonade), target present on 50% of trials; block start (alcoholic vs non-alcoholic) counterbalanced (pp. 8–9). Questionnaires always preceded the task (p. 10).
- **Unit and repetition.** Participant-level condition means of trial RTs (correct responses only), collapsed over the two alcoholic and the two non-alcoholic blocks (p. 8). 32 trials per Target × Presence cell (Table 1 note, p. 26). Participant-level RT scores beyond 3 SD of the sample mean were replaced by the next lowest/highest score (two participants; p. 11).
- **Manipulation against the construct.** Construct: attentional bias towards alcohol. Manipulation: target type (left-hanging beer or red-wine bottle vs left-hanging lemonade or cola bottle) in 24-item arrays of matched alcoholic and non-alcoholic distractors equated for dominant colour and luminosity (pp. 7–8). Measure: "Quicker RT was used as an index of AB" (p. 8).
- **Direction and scale.** Alcoholic RT lower than non-alcoholic RT; RT in seconds. Effect sizes: partial eta squared and Cohen's dz (p. 10).
- **How the parts combine.** The headline claim is the Target main effect (pooled over Presence). The authors add that the Target effect holds within both present and absent trials ("ps < .01") and that all AB difference scores differ from zero ("ps < .001"). The headline rests on the main effect; the simple effects are corroborating (an "all" pattern across Presence levels is asserted, not required by the headline).
- **Decision criterion.** Null-hypothesis significance testing at alpha = .05 (power analysis, p. 6; Table 2 note "p < .050", p. 27). "All main effects and interactions were analysed with Bonferroni corrections" (p. 10); the number of comparisons corrected for is not stated.

### C2: AUDIT scores positively predict alcohol attentional bias

- **Quotes.**
  - Abstract, Findings (p. 2): "... which was predicted positively by AUDIT scores (p = .013, R2 = .06%)."
  - Results (p. 12): "The regression revealed that alcohol consumption and related problems (AUDIT) predicted alcohol-related AB positively (β = .25; F[1, 97] = 6.47, p = .013, R2 = .06%). This relationship is illustrated in Figure 2."
  - Discussion (p. 15): "Findings indicated that AUDIT scores explained a small yet significant proportion of variability in alcohol-related AB. This serves to validate our task for the assessment of alcohol-related AB"
- **Plain-language claim.** Participants with higher AUDIT scores (more hazardous drinking and alcohol-related problems) showed a larger speed advantage for alcoholic targets.
- **Estimand.** Slope of the participant-level AB difference score (non-alcoholic RT minus alcoholic RT, seconds; positive = AB towards alcohol; pp. 10–11) on AUDIT total score (0–40) in Step 1 of a hierarchical OLS regression (AUDIT alone); reported as unstandardised b with 95% CI and SE, standardised β, and the Step 1 F test and R² (Table 3, p. 28; text p. 12; Figure 2, p. 31).
- **Population, design, unit.** As C1 (N = 99, one AB score per participant, cross-sectional). Questionnaires completed before the task (p. 10).
- **Measure against the construct.** Predictor: AUDIT, 10-item measure of "harmful and hazardous alcohol consumption, drinking behaviours, and alcohol-related problems" (p. 9), total score 0–40. Outcome: the AB difference score from the VCS task.
- **Direction and scale.** Positive slope (higher AUDIT → larger positive AB score). The R² is printed with a percent sign (".06%") in the abstract and text, while Table 3 and Figure 2 give it as a proportion; read as a proportion of variance explained.
- **How the parts combine.** Single coefficient; claim holds if the Step 1 AUDIT slope is positive and significant.
- **Decision criterion.** alpha = .05 (Table 3 asterisk marks Step 1 change and β; Table 4 note "* p < .050", p. 29). No correction across the three hierarchical steps is stated.

### C3: The VCS task measures RT with high internal reliability, superior to other AB paradigms

- **Quotes.**
  - Abstract, Findings (p. 2): "The VCS task achieved excellent reliability (α > .79), superior to other paradigms."
  - Abstract, Conclusions (p. 2): "The Visual Conjunction Search task presents as a highly reliable method for assessing alcohol-related attentional bias"
  - Results (p. 11): "Internal reliabilities for the VCS task are shown in Table 1. Using the Cocron application (66), we performed statistical comparisons between these estimates of internal reliability and those reported in previous research using the visual probe and addiction Stroop tasks (21,23; see File S2). This revealed that our VCS task significantly outperformed 69% of these former studies."
  - Discussion (p. 14): "We have shown that the VCS task achieves estimates of reliability that are markedly higher than these other tasks."
- **Plain-language claim.** Trial-level RTs within each condition of the task are highly internally consistent, and this consistency is significantly higher than that reported for visual-probe and addiction-Stroop tasks in most earlier studies.
- **Estimand.** McDonald's ω and Cronbach's α computed over the 32 trial RTs (items) within each Target × Presence cell (Table 1, p. 26); plus the share of prior visual-probe/Stroop reliability estimates (from refs 21 and 23) that the VCS estimates significantly exceed in Cocron comparisons of alpha coefficients (p. 11; File S2, not in the packet).
- **Population, design, unit.** As C1; reliability across participants of 32 trial-level RTs per cell. Whether incorrect trials are excluded before computing reliability is not stated.
- **Measure against the construct.** Internal consistency of the RT measure in each condition. Note that reliability is reported for condition RTs, not for the AB difference score that C1 and C2 use as the index of AB.
- **Direction and scale.** Higher is better; coefficients on 0–1. No numerical threshold for "excellent" is given; the abstract cites "α > .79".
- **How the parts combine.** "Excellent reliability" is asserted over all four cells (the abstract bound "α > .79" covers the lowest cell). The superiority part is a proportion of pairwise significance tests (69%).
- **Decision criterion.** Not stated for "excellent". For the Cocron comparisons, the significance level and any multiplicity correction are not stated.

## Secondary claims

- **SC1 (null for craving and drinking motives; preregistered H2).** "Contrary to predictions, subjective craving and drinking motives did not account significantly for additional variance (ps > .05)." (p. 12). "Against predictions, however, subjective craving and drinking motives did not explain any unique variance in alcohol-related AB." (p. 15). Rests on Table 3 Steps 2 (ACQ-SF-R added) and 3 (four DMQ-R-SF subscales added) R² changes and coefficients (p. 28).
- **SC2 (exploratory bivariate associations).** "Interestingly, this revealed that alcohol use, subjective craving and social drinking motives each showed a weak but significant positive relationship with alcohol-related AB (p < .028). ... This confirmed that each predictor significantly explained 4-5% of variance in alcohol-related AB exhibited on the VCS task." (p. 12; Table 4, p. 29). Labelled "Exploratory Analyses" and "data-driven".
- **SC3 (construct validity).** "Our investigation demonstrated the high reliability and validity of this measure of alcohol-related AB; performance on the VCS task was itself predictive of, and associated with other known predictors of alcohol consumption." (p. 13). An interpretive synthesis of C2, C3 and SC2.
- **SC4 (main effect of Presence; manipulation check).** "There was also a significant main effect of Presence (F[1, 98] = 263.16, p < .001, ηp2 = .73), with participants quicker to detect the target when it was present relative to absent" (p. 11).
- **SC5 (exclusions do not matter).** "Importantly, these exclusions do not alter the reported findings (see File S1)." (p. 7). File S1 is not in the packet.

## Authors' stated limitations

- p. 16: "First, to avoid any influence of alcohol-related images on measures of subjective craving (65), we administered all questionnaires before the VCS task. In doing so, however, we may have introduced the reverse order effect; self-reported craving may have influenced alcohol-related AB. This could be avoided easily by counterbalancing."
- p. 16: "Second, given the high proportion of students in the present sample who met the threshold for harmful alcohol use and related problems, future research should assess whether our findings extend to (non-student) samples reporting lower alcohol consumption or non-drinkers."
- p. 16: "Relatedly, further studies are needed to identify other sources of individual differences in AB towards alcohol; for example, while we have revealed that AUDIT scores are an important predictor, we did not consider other factors that might exert a confounding influence on this relationship (e.g., socio-demographic)."
- p. 15 (on the contrast with their earlier study): "it is likely that these contrasting results reflect heterogeneity in participants' alcohol consumption and drink-related behaviours."

## Data availability and exemptions

- p. 1: "Data Availability Statement: The pre-registration protocol, data and supporting information files for this study are available via the Open Science Framework (OSF): https://osf.io/46sn8/"
- p. 6: "The pre-registration protocol, data, and supporting information files are available via https://osf.io/46sn8/."
- No data-availability exemption or restriction is stated. The paper does not say whether the released data are trial-level (needed for C3's ω/α and for C1's outlier handling) or participant-level only.

## Preregistration and stated deviations

- Stated deviation (p. 11): "It is important to note that as a deviation from the pre-registration, the regression analysis entered the four sub-scales of the DMQ-R-SF separately (see File S1)."
- Further differences between the preregistration and the paper, not flagged as deviations by the authors:
  - H2 was registered as "A multiple regression analysis" (prereg p. 2); the paper runs a three-step hierarchical regression (p. 10).
  - ACQ-SF was registered as a mean score (prereg p. 1); the paper computes a total score, range 12–84 (p. 9).
  - DMQ was registered as one mean score over all 12 items (prereg p. 2); the paper uses four subscale means (pp. 10–11).
  - The registered exclusion rules are multivariate outliers and observed disengagement (prereg p. 2). The paper's main exclusion, under 50% task accuracy (27 participants), and the exclusion of AUDIT = 0 participants are not in the registration (p. 7).
  - The registration names partial eta squared = .09 / d = .50 for the power analysis (prereg p. 2); the paper reports a G*Power calculation for d = .50, dz = .35, giving 88 (p. 6).
- The registered H1 analysis (2 × 2 repeated-measures ANOVA on RT) and the registered winsorising rule (3 SD, recoded to next highest/lowest score) match the paper.
