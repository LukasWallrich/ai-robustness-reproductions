# External candidates

Ideas from a paper-only reviewer that saw no data, code, memo or earlier result. They are unproven hypotheses with no vote and no protection. Severity is the reviewer's opinion.

The review is partial: some stages did not finish, so a missing topic is not a clean one. 3 additional candidate(s) were routed to post-lock review.

## X-01 (major)

- **Blinding status:** outcome-blind
- **Concern:** The probe distinguishes selected response categories, but the categories do not establish the claimed shift from internally to externally oriented attention.
- **Reasoning:** The task-focus option includes thinking about one's performance, which can be internally oriented. The external-distraction option includes noticing sounds or bodily sensations without requiring that they interrupted the task. Attending to the added music is a plausible reason to select this option, and thoughts about the music can also fit the broad task-unrelated option. The item does not distinguish those possibilities or identify distraction by the surrounding environment. Faster responses before task-focus reports support a behavioral distinction for some categories, but say little about where attention was directed within a selected category.
- **Counterargument:** Both conditions used the same wording, the category differences recur in both experiments, and task-focus is associated with faster responses than mind-wandering in both. The probe is therefore informative about participants' experience and its behavioral correlates. The original Unsworth and Robison instrument, however, separated self-monitoring from task-focus and explicitly asked whether external sensations were distracting.
- **Suggested remedy:** Describe the effects as changes in endorsement of the named categories. If instructions distinguished performance monitoring, hearing the music and being distracted by it, report that wording. Reserve the directional interpretation for evidence that distinguishes the actual target of attention.
- **Source (manuscript, p. 6):** “1. I am thinking about things unrelated to the task. 2. I am focused on the task or how I am doing it.”
- **Source (manuscript, p. 6):** “I am thinking about the things around me (people, sights, sounds, the temperature) or about sensations in my body (hunger, thirst, pain).”
- **Source (manuscript, p. 15):** “is a valid measure of fluctuations in attentional state as expressed in behaviour.”
- **Source (manuscript, p. 16):** “increases externally oriented task-focus states and external-distraction states”
- **Source (manuscript, p. 6):** “I am focused on the task or how I am doing it.”
- **Source (manuscript, p. 6):** “I am thinking about the things around me (people, sights, sounds, the temperature) or about sensations in”
- **Source (manuscript, p. 2):** “the experience of being distracted by environmental stimuli/bodily sensations”
- **Source (manuscript, p. 15):** “shifts the focus of attention externally”
- **Source (manuscript, p. 15):** “is a valid measure of fluctuations”

## X-02 (major)

- **Blinding status:** outcome-blind
- **Concern:** The mediation models do not define the two attentional-state scores or identify the observational unit and denominator used to estimate their indirect effects.
- **Reasoning:** The baseline analyses code each category against all remaining responses. A mediation model could instead compare just the two named categories on eligible probe rows, take their proportion difference over all valid probes, or calculate a within-participant condition summary. Those choices estimate different effects. In a shell-calculated illustration with 30 probes, 15 target and 12 mind-wandering responses give a target-minus-mind-wandering proportion of .100 and a target share among the pair of .556. Four target and three mind-wandering responses give .033 and .571, reversing the ranking. Restricting to the pair would also select a set of observations whose composition can change with music. The manuscript does not identify whether mood and alertness were averaged or matched by probe, how the unnamed states and missing values were handled, or whether participant pairs were preserved in the bootstrap. A probe-level analysis can weight frequent eligible responders more and mix within- and between-participant associations.
- **Counterargument:** The use of PROCESS and its description of logistic regression are consistent with a trial-level binary contrast, and the within-participant design could have been preserved in preprocessing or resampling. Neither is specified. A valid conditional contrast could support a shift in the odds of one state versus another among those two states, while the headline interpretation describes changes in the frequency of each state.
- **Suggested remedy:** For each attentional mediation, give the exact outcome formula or binary codes, reference category, eligible states, missing-response rules, units and row and participant counts by condition. Specify how the two ratings enter each row, the model link, and what was resampled. Interpret effects on the resulting denominator and scale.
- **Source (manuscript, p. 9):** “in one model mind-wandering states were compared to all other states as the reference category”
- **Source (manuscript, p. 12):** “the balance of mind-wandering versus task-focus states (decrease in mind-wandering and increase in task-focus states)”
- **Source (manuscript):** “unstandardised indirect effects were computed for each of 5000 bootstrapped samples”
- **Source (manuscript, p. 12):** “of mind-wandering versus task-focus states (decrease in mind-wandering and increase in task-focus states)”
- **Source (manuscript):** “ordinary least squares and logistic regression path analysis modelling”
- **Source (manuscript, p. 9):** “one model mind-wandering states were compared to all other states as the reference category”

## X-03 (major)

- **Blinding status:** outcome-blind
- **Concern:** The reaction-time analyses do not specify enough trial eligibility and trimming detail to establish whether the headline effect, the probe-linked validity evidence and the indirect effects use the same performance outcome.
- **Reasoning:** The schedule implies 155 go opportunities per participant per condition, or 32,860 and 23,870 across the two conditions in Experiments 1 and 2. Applying all 1,084 reported exclusions to those scheduled go trials would leave 55,646 across both experiments, assuming no other losses. The paper does not show the condition-specific counts, whether false-alarm latencies entered any RT analysis, or what was done for probes following correct withholds. Under the illustrative assumption of six probes drawn uniformly from all 34 trials in each block, about 5,799 Experiment 1 probes would follow go trials before trimming, out of 6,360 probes. The RT-by-state test reports 6,301 degrees of freedom. Degrees of freedom are not row counts, but the proximity to the full probe total makes the sampling rule worth clarifying. The upper cutoff was inherited from the time for the analogue display to revolve, while the current digital go clock continues until response. If very long responses represent lapses and are distributed differently by condition, the trimmed mean can favor a condition with more such lapses. In a calculated illustration, 154 responses at 525 ms and one at 6,400 ms average 525 ms after trimming and 562.90 ms before trimming. A comparison with all 155 responses at 533 ms reverses the ranking.
- **Counterargument:** The cutoff is stated, is applied on the same nominal scale in both conditions and has precedent. Excluded values may be recording artifacts. The probes may have been scheduled only after go trials, and the reported main-effect t statistics yield two-sided p values of .04752 and .03005 using the printed degrees of freedom. Those checks support the reported significance to rounding, but do not establish eligibility, the meaning of tail responses or how RT was joined to mediator ratings.
- **Suggested remedy:** Report counts by condition for raw go responses, false starts, long responses and the rows used for each RT analysis. Specify probe eligibility, the treatment of no-go trials, and whether mediation used matched probe-trial RTs or a condition summary. If valid long responses differ by condition, report a corresponding lapse or robust RT summary, or delimit the performance conclusion to retained latencies.
- **Source (manuscript, p. 6):** “for go-trials the clock only stopped after participants made a response”
- **Source (manuscript, p. 6):** “No-go trials were presented three times during each of the blocks of 34 trials”
- **Source (manuscript, p. 6):** “In all, they were presented with six thought-probes per block of 34 trials.”
- **Source (manuscript, p. 10):** “numbers below 100 ms or above 5000 ms were excluded (in total 1084 data points)”
- **Source (manuscript, p. 10):** “t(6301) = 4.863, p < 0.001”
- **Source (manuscript, p. 6):** “as for go-trials the clock only stopped after”
- **Source (manuscript, p. 10):** “100 ms or above 5000 ms were excluded (in total 1084 data points)”
- **Source (manuscript, p. 10):** “for the analogue version of the clock to complete a full”
- **Source (manuscript, p. 10):** “by measuring RTs for trials immediately after which”

## X-04 (major)

- **Blinding status:** outcome-blind
- **Concern:** The Experiment 2 false-alarm means and SDs do not reconcile as summaries of the binary no-go outcome defined in the methods.
- **Reasoning:** With 15 no-go trials per condition for each of 77 completers, the scheduled cell size is 1,155. The displayed means uniquely correspond to 762 and 820 false alarms at that denominator, yielding sample SDs of 0.4740 and 0.4540, respectively. Code also enumerated every smaller possible binary cell size and found no size that reproduces either printed mean–SD pair at three-decimal precision.
- **Counterargument:** The fitted test is arithmetically consistent with its own coefficient and SE. The descriptive means and SDs might also be calculated on different levels or from model predictions. The description gives no such basis, so the discrepancy concerns the reported descriptive support and does not by itself invalidate the fitted contrast.
- **Suggested remedy:** Give each condition's observed false-alarm count and denominator, specify the aggregation and event coding for its descriptives, and correct any transcription errors.
- **Source (manuscript, p. 10):** “False alarm was a binary dependent variable derived from responses to no-go trials that were either correct withholds or false alarms.”
- **Source (manuscript, p. 11):** “false alarms were lower in the music-present (M = 0.660, SD = 0.452) than in the music-absent condition (M = 0.710, SD = 0.473), t(2306) = −2.911, p = 0.004 (b = −0.270, SE = 0.093).”
- **Source (manuscript, p. 10):** “False alarm was a binary dependent variable derived from”
- **Source (manuscript, p. 11):** “false alarms were lower in the music-present (M = 0.660, SD = 0.452) than in the”
- **Source (manuscript, p. 11):** “music-absent condition (M = 0.710, SD = 0.473), t(2306) = −2.911, p = 0.004 (b = −0.270, SE = 0.093).”
- **Source (manuscript, p. 6):** “No-go trials were presented three times during”
- **Source (manuscript, p. 4):** “In total, 77 participants completed the experiment”

## X-05 (major)

- **Blinding status:** outcome-blind
- **Concern:** The lower reaction-time cutoff does not establish that retained responses were made after participants could identify the clock direction. Retained anticipations could contribute to the reported speed advantage.
- **Reasoning:** The manuscript reads its timing citation as validating responses whose recorded latency exceeds 100 ms. The cited benchmark instead discusses how much measurement error a study can tolerate and documents positive recording lag. A constant lag can cancel in a paired comparison of unfiltered means while still moving anticipatory presses across a fixed cutoff. In a shell-calculated illustration, both conditions have genuine responses recorded at 525 ms. If three of 155 music trials instead contain anticipatory presses recorded at 105 ms, the retained mean is 8.13 ms faster even though genuine response speed is unchanged. This illustrates sensitivity at the reported effect size and supplies no estimate of how often anticipation occurred.
- **Counterargument:** The 100-ms rule follows standard PVT practice, and the same task and equipment were used within participants. The task may also have flagged pre-onset keys separately or recorded accurate display onset and key timestamps. Stable timing offsets and equal anticipation rates would largely preserve the paired contrast. The timing citation and pooled exclusion count do not establish those conditions.
- **Suggested remedy:** Clarify how physical stimulus onset and pre-onset keys were handled, correct the interpretation of the timing citation, and use existing records to show whether the speed contrast survives a sensitivity check for plausible anticipatory responses.
- **Source (manuscript, p. 10):** “also ensured that RTs could be measured accurately given that, as a recent study highlighted, online platforms are reasonably accurate and reliable for measuring RTs above 100 ms90.”
- **Source (manuscript, p. 10):** “numbers below 100 ms or above 5000 ms were excluded (in total 1084 data points)”
- **Source (manuscript, p. 10):** “are reasonably accurate and reliable for measuring RTs above 100”
- **Source (manuscript, p. 6):** “The task of the participants was to stop the clock counting upwards as soon as they could”
- **Source (manuscript, p. 10):** “participants had faster RTs in the music-present than in the music-absent condition”

## X-06 (major)

- **Blinding status:** outcome-blind
- **Concern:** The indirect effects may depend on treating the steps of the five-category ratings as equally spaced and interchangeable in the path equations.
- **Reasoning:** An increase in the mean of a 1–5 score can represent movement from low to middle ratings even as the highest ratings become less frequent. A single numeric slope then imposes a particular relationship between those changes and reaction time or reported attention. In an illustrative weighted regression, alertness probabilities without and with music were (.08, .22, .45, .18, .07) and (.05, .16, .45, .30, .04). Reaction time was set to 650 minus 40 times the original category number. The ordinary product was −7.20 ms with 1–5 scores and +0.28 ms when the same ordered responses were scored (1, 1.375, 1.75, 2.125, 5). This example uses unchanged behavioral observations and illustrates scoring sensitivity. The manuscript gives no category distributions or flexible rating–outcome slopes to show whether sensitivity of this kind matters in its data.
- **Counterargument:** Treating a five-point scale as approximately interval can be a useful analysis of the observed score. If music shifts responses upward across thresholds and adjacent steps relate similarly to the outcome, the reported directions may be stable. The replication supports the original scoring, while the published summaries leave those shape assumptions untested.
- **Suggested remedy:** Report condition-specific rating frequencies and check a principal indirect association using category-specific or ordinal mediator models that preserve the participant pairing. Otherwise limit the interpretation to associations under the reported scoring.
- **Source (manuscript, p. 6):** ““indicate how alert you feel at this moment” on a scale from 1 (Not alert at all) through to 5 (Very alert).”
- **Source (manuscript, p. 12):** “using the 4.0 version of the PROCESS macro (an observed variable ordinary least squares and logistic regression path analysis modelling tool91)”
- **Source (manuscript, p. 6):** “on a scale from 1 (Not alert at all) through to 5 (Very alert)”
- **Source (manuscript, p. 7):** “on a scale from 1 (Very negative) through to 5 (Very positive)”
- **Source (manuscript):** “unstandardised indirect effects were computed for each of 5000 bootstrapped samples”
