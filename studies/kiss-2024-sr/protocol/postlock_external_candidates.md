# Post-lock external candidates

Ideas from the paper-only external review whose generating or verifying stage may have inspected the study's released code, data, supplement, or (in blind-to-prior mode) prior published critiques. Forbidden from Step 2 pre-lock planning packets; reviewed post-lock in Step 4A as data-aware Tier 2 diagnostic candidates only (never promoted to Tier 1).

The review is partial: some stages did not finish, so a missing topic is not a clean one. 3 candidate(s) routed for Step 4A post-lock diagnostic review.

## PX-01 (major)

- **Blinding status:** data-aware
- **Routing reason:** Shared upstream study_map (11 calls) had no OSF/data/critique exposure, and review-design #21 (fetch https://osf.io/8u6bm) returned Internal Error; however, verification-design-1 (the batch verifying design:2:design-03, e.g., CONSORT crossover carry-over in #6/#39/#41/#46/#50 and Kiss & Linnell 2021 10-min break in #19) succeeded in #62-#65 fetching https://api.osf.io/v2/nodes/8u6bm/files/osfstorage/ and both subfolder endpoints (65e58a3b85203701898803af, 65e58a444dfd8c019c27f31b), directly inspecting the OSF repository structure (Experiment 1 and Experiment 2 folders containing Raw data.xlsx and Music tracks.xlsx with no scripts/other files), while verification-design-2 #11 returned only the bare 'OSF' shell.
- **Concern:** The reported crossover analysis does not establish whether the music contrast is robust to session period and carry-over, and the order assignment cannot be reconstructed for Experiment 2.
- **Reasoning:** The two sequence counts, 51 and 55, sum to Experiment 1's 106 completers. Experiment 2 reports 77 completers without a separate sequence split. The sequence allocation method is unreported in both experiments. A within-condition trial number that restarts at 1 and a random effect for sequence do not directly account for a first-versus-second-period shift or for residual effects of hearing music first. Persisting alertness, contrast with the preceding period, practice, or recovery could affect the second period differently by sequence.
- **Counterargument:** The within-participant design, near-balanced reported split, compulsory ten-minute interval and time-on-task covariate reduce plausible order bias. The cited laboratory study used a similar interval. A common period shift can cancel under balanced sequences, but cancellation is not guaranteed for a sequence-dependent carry-over effect. The paper does not show period-specific estimates or evidence that the outcomes returned to baseline.
- **Suggested remedy:** Report how sequences were allocated and their counts for both experiments. Show outcomes by sequence and period and report a period-adjusted contrast. Use the first period as a sensitivity comparison if the allocation permits it, with the shared music calibration in Experiment 2 made explicit.
- **Source (manuscript, p. 3):** “51 participants completed first the music-present condition and then the music-absent condition, and 55 participants completed first the music-absent condition”
- **Source (manuscript, p. 4):** “In total, 77 participants completed the experiment”
- **Source (manuscript, p. 7):** “The ten-minute break was added to reduce the carry-over effects of the music and help participants recover from the fatigue”
- **Source (manuscript, p. 8):** “adding time-on-task as a covariate and presentation order as a random effect to the linear mixed models”
- **Source (manuscript, p. 3):** “tions in counterbalanced order (i.e., 51 participants completed first the music-present condition and then the”
- **Source (manuscript, p. 3):** “The design for the two experiments were the same.”
- **Source (manuscript, p. 7):** “break was added to reduce the carry-over effects of the music and help participants recover from the fatigue”
- **Source (manuscript, p. 8):** “as a covariate and presentation order as a random effect to the linear mixed models”

## PX-02 (major)

- **Blinding status:** data-aware
- **Routing reason:** While study_map was clean and review-consistency's OSF attempts (#8 curl, #12/#13 searches) returned nothing, consistency:12:C13's verifying stage verification-consistency-2 (whose #15 script checks C13's mood-first vs. arousal-first serial mediation simulation) succeeded in #11-#14 fetching https://api.osf.io/v2/nodes/8u6bm/files/osfstorage/?view_only=6cb767fe69ea484982c5ed578423529e and both experiment subfolder endpoints (65e58a3b85203701898803af, 65e58a444dfd8c019c27f31b), directly inspecting the OSF repository file listings and byte sizes (Experiment 1: Raw data.xlsx 1,262,762, Music tracks.xlsx 62,275; Experiment 2: Raw data.xlsx 897,615, Music tracks.xlsx 26,686).
- **Concern:** Five of the six arousal-first serial results are reported only as nonsignificant, leaving their sizes and precision unavailable for the paper's comparison of orders.
- **Reasoning:** Both orders were announced for the three reported outcomes. The Results give complete serial IE and interval summaries for all six mood-first fits and one arousal-first fit. For Experiment 2 task-focus, both experiments' external-distraction contrasts and both RT models, they provide no arousal-first estimate or interval. Those omissions leave similar but less precise estimates indistinguishable from negligible or oppositely signed effects.
- **Counterargument:** The text accurately describes the pattern of threshold crossings and gives the one clearly negative reverse-order result. That is enough to count statistically significant fits. It is insufficient to compare the estimated effects across orders.
- **Suggested remedy:** Report the indirect effect and interval for every tested order, outcome and experiment. Keep any difference in statistical significance distinct from a comparison of effect sizes.
- **Source (manuscript, p. 3):** “mediation analyses incorporating both orders—mood valence as mediator one and arousal as mediator two, and arousal as mediator one and mood valence as mediator two—were explored.”
- **Source (manuscript):** “However, the mediation analysis in which subjective arousal was mediator one and mood valence was media- tor two did not show a significant serial mediation effect.”
- **Source (manuscript, p. 16):** “the serial mediation effects were not significant in most cases”
- **Source (manuscript, p. 3):** “orders—mood valence as mediator one and arousal as mediator two, and arousal as mediator one and mood”
- **Source (manuscript):** “tor two did not show a significant serial mediation effect.”
- **Source (manuscript, p. 16):** “When arousal was the first mediator (and mood the sec”
- **Source (manuscript, p. 16):** “performance, the effects of mood precede those of arousal.”

## PX-03 (major)

- **Blinding status:** data-aware
- **Routing reason:** While study_map was clean and review-consistency's OSF attempts (#8 curl, #12/#13 searches) returned nothing, consistency:13:C14's verifying stage verification-consistency-2 (whose #15 script checks C14's RT direct/serial arithmetic -7.785+10.297 and -8.100+13.335) succeeded in #11-#14 fetching https://api.osf.io/v2/nodes/8u6bm/files/osfstorage/?view_only=6cb767fe69ea484982c5ed578423529e and both experiment subfolder endpoints (65e58a3b85203701898803af, 65e58a444dfd8c019c27f31b), directly inspecting the OSF repository file listings and byte sizes (Raw data.xlsx and Music tracks.xlsx in Experiment 1 and Experiment 2).
- **Concern:** The RT mediation reporting does not establish how the indirect effects relate to the observed 8 ms speed advantage.
- **Reasoning:** The mood-only RT indirect estimates have magnitudes of 10.297 and 13.335, larger than the mixed-model condition differences of 7.785 and 8.100 ms. Both mood-first serial estimates also exceed their respective mixed-model differences. As an illustration, if the simple mood models used the same RT sample, time scale, estimand and coding as the mixed models, total minus indirect would give direct effects of +2.512 and +5.235 ms on the music-present-minus-absent scale. That would indicate opposing direct and indirect associations. The report supplies no corresponding total or direct PROCESS effects to determine whether that interpretation applies.
- **Counterargument:** An indirect effect can exceed a total effect, and the mixed model and PROCESS can target different RT samples or adjustments. The arithmetic is conditional and supplies no evidence that the authors fitted an invalid model.
- **Suggested remedy:** Give the direct, total and relevant component indirect effects from the same RT mediation fits, with their coding and analysis sample, and explain their relation to the mixed-model result.
- **Source (manuscript, p. 10):** “b = 7.785, SE = 3.928”
- **Source (manuscript, p. 10):** “b = 8.100, SE = 3.733”
- **Source (manuscript, p. 12):** “and on RT, IE = −10.297”
- **Source (manuscript, p. 12):** “and also on RT, IE = −13.335”
- **Source (manuscript, p. 15):** “the increase in performance with music is the result of increased mood and increased arousal”
- **Source (manuscript, p. 10):** “t(7531.235) = 1.982, p = 0.047 (b = 7.785, SE = 3.928; see Fig. 4)”
- **Source (manuscript, p. 10):** “t(6109.310) = 2.170, p = 0.030 (b = 8.100, SE = 3.733; see Fig. 4)”
- **Source (manuscript, p. 14):** “on RT, IE = −8.420, 95% lower limit CI = −11.467, 95% upper limit CI = −5.594.”
