# Claims: Kiss & Linnell (2024), Scientific Reports 14:9485

"The role of mood and arousal in the effect of background music on attentional state and performance during a sustained attention task." doi:10.1038/s41598-024-60218-z. Page numbers are the journal's printed pages (they equal the PDF page index).

## Shared design (applies to every focal claim)

- **Design.** Two online experiments, each fully within-subject: every participant did the Psychomotor Vigilance Task (go/no-go version, 5 blocks × 34 trials per condition) once with and once without their own self-selected music playlist, in counterbalanced order (p. 3, 6). Experiment 1: music vs relative silence. Experiment 2: continuous office noise with vs without music superimposed (p. 3, 6–8).
- **Population.** Goldsmiths BSc Psychology students who normally listen to background music during attention-demanding tasks (Experiment 2: during such tasks in a noisy environment); Experiment 1 N reported on p. 4, Experiment 2 N reported on p. 4. Different people in the two experiments (p. 4).
- **Measures.** Six thought-probes per block, each a four-way choice: mind-wandering, task-focus, external-distraction, mind-blanking (p. 6). After each probe, subjective arousal ("how alert you feel", 1–5) and mood valence (1–5) (p. 6–7). Reaction time (RT, ms) on go trials; false alarms on no-go trials (p. 6, 10).
- **Unit and repetition.** Trial/probe-level observations nested in participants (repeated measures across two conditions, five blocks each). The mixed models use trial-level data; the PROCESS mediation models are described as "observed variable" OLS/logistic path models (p. 12) and the paper does not say how clustering by participant is handled there.
- **Models as described.** Effects of music P/A: "linear mixed model" with subjects and presentation order as random effects and music P/A as fixed effect (p. 9–12); the Results introduction says time-on-task was added as a covariate (p. 8), but the model descriptions list only the fixed effect of music P/A. Attentional-state outcomes are modelled one state at a time as binary (state vs all other states) (p. 9), still called a "linear mixed model". Mediation: PROCESS v4.0, unstandardised indirect effects (IE) with 95% CIs from 5000 bootstrap samples (p. 12–14). Coding of X and Y in PROCESS is not stated.
- **Decision criterion.** No alpha level, correction or other threshold is stated explicitly. Effects are called "significant" on the basis of printed p values (p = 0.047 is treated as significant, p. 10), and mediation is reported with "95% lower limit CI" and "95% upper limit CI" (p. 12–14), so significance there is read from the 95% bootstrap interval. No multiplicity correction is mentioned anywhere.

## Focal claims

### C1. Music decreases mind-wandering and increases task-focus (both experiments)

- **Quote.** "In both experiments, music decreased mind-wandering and increased task-focus." (p. 1, Abstract). Discussion: "Focusing on the effect of background music on attentional state, in both experiments, background music decreased mind-wandering states and increased task-focus and external-distraction states." (p. 14)
- **Plain language.** Listening to one's own music while doing a boring vigilance task at home made people report fewer mind-wandering and more task-focus states than doing it without music, with silence (Exp 1) or office noise (Exp 2) as the comparison.
- **Estimand.** Within-person difference, music-present vs music-absent, in the probability of reporting (a) mind-wandering and (b) task-focus at a thought-probe, each against all other states.
- **Population / design / unit.** As above; probes nested in participants; two independent experiments.
- **Manipulation and measure vs construct.** Construct "attentional state"; measured by single forced-choice self-report thought-probes. Manipulation is the participant starting/stopping their own playlist, not checked during the task (p. 7: "whether they followed these instructions was not otherwise checked during the task").
- **Direction and scale.** Mind-wandering lower and task-focus higher with music. Coefficients are on the model's scale for a binary outcome (link not stated); text states the coefficient contrasts music-absent with music-present (positive b = more in music-absent).
- **Combination.** All four cells: {MW, TF} × {Exp 1, Exp 2}, each significant in the stated direction.
- **Criterion.** Significant music P/A effect (implicitly p < .05, not stated).
- **Targets.** `e1_tf_music_*`, `e1_mw_music_*`, `e2_tf_music_*`, `e2_mw_music_*`; sample sizes `e1_n_participants`, `e2_n_participants`.

### C2. Music speeds reaction time and increases low-arousal external-distraction states (both experiments)

- **Quote.** "Unlike in previous laboratory studies, in both experiments music also led to faster reaction times while increasing low-arousal external-distraction states." (p. 1, Abstract). Discussion: "it was linked to faster reaction times in both experiments" (p. 15); "the present results showed that task-focus states were linked to the highest arousal level, followed by external-distraction and mind-wandering states" (p. 15).
- **Plain language.** With music, people responded faster on go trials and more often reported being distracted by their surroundings; those external-distraction states were associated with lower self-reported alertness than task-focus states.
- **Estimand.** (a) Within-person difference in mean RT (ms), music-present vs music-absent; (b) within-person difference in the probability of reporting external-distraction; (c) qualifier "low-arousal": the difference in subjective arousal between probes reporting task-focus and probes reporting external-distraction (pooled across conditions).
- **Population / design / unit.** As above. RT is trial-level, with RTs below 100 ms or above 5000 ms excluded (count printed on p. 10, split by experiment not given).
- **Manipulation and measure vs construct.** Performance = RT on a go/no-go PVT; "low arousal" = single-item self-rated alertness, which the authors call "an exploratory measure" (p. 6).
- **Direction and scale.** RT lower with music (printed b positive = slower in music-absent, in ms). External-distraction higher with music (printed b negative = fewer in music-absent). Arousal lower in external-distraction than in task-focus (printed b negative for task-focus vs external-distraction contrast).
- **Combination.** All of: RT effect in Exp 1 and Exp 2; external-distraction effect in Exp 1 and Exp 2; the "low-arousal" qualifier rests on the task-focus vs external-distraction arousal contrast in each experiment.
- **Criterion.** Significant effect (implicitly p < .05; Exp 1 RT printed p is close to that threshold).
- **Targets.** `e1_rt_music_*`, `e2_rt_music_*`, `e1_ed_music_*`, `e2_ed_music_*`, `e1_arousal_tf_vs_ed_*`, `e2_arousal_tf_vs_ed_*`, `rt_excluded_points`.

### C3. Music raises mood and arousal, and each separately mediates music's effects on attentional state and RT (both experiments)

- **Quote.** "Importantly, mood and arousal increased with music and were shown to mediate its effects on reaction time and for the first time attentional state, both separately and together." (p. 1, Abstract). Discussion: "Results showed that background music indeed increased both positive mood and subjective arousal in both experiments." (p. 15); "Importantly, mood and arousal—separately and together—mediated the effect of background music on the balance of mind-wandering versus task-focus states, and the balance of mind-wandering versus external-distraction states, in both experiments. Additionally, mood and arousal mediated the effect of background music on reaction time." (p. 15)
- **Plain language.** Music made people feel more positive and more alert, and each of those changes on its own statistically accounts for part of music's effect on (i) mind-wandering vs task-focus, (ii) mind-wandering vs external-distraction, and (iii) RT.
- **Estimand.** (a) Within-person difference in mood valence and in subjective arousal (1–5 scales), music-present vs music-absent. (b) Unstandardised simple indirect effect X → M → Y with X = music P/A, M = mood valence or subjective arousal, Y ∈ {MW vs TF balance, MW vs ED balance, RT}.
- **Population / design / unit.** As above. Y for the "balance" outcomes is a binary contrast restricted to probes with one of the two named states (p. 12, inferred from "balance of mind-wandering versus task-focus states"; the exact subsetting is not spelled out). Unit for PROCESS: observations, clustering handling not stated.
- **Manipulation and measure vs construct.** "Mood" = single-item mood valence; "arousal" = single-item self-rated alertness (exploratory measure, p. 6). Both measured at the same probe as the attentional-state report, i.e., mediator and outcome are concurrent.
- **Direction and scale.** Mood and arousal higher with music (printed b negative = lower in music-absent). Indirect effects: positive for the two balance outcomes and negative for RT as printed (sign depends on unstated X/Y coding).
- **Combination.** All of: mood and arousal increase in both experiments (4 cells), and the 95% CI excludes zero for every simple indirect effect: 2 mediators × 3 outcomes × 2 experiments = 12 cells.
- **Criterion.** Main effects: significance (implicit p < .05). Mediation: 95% bootstrap CI excluding zero.
- **Targets.** `e{1,2}_mood_music_*`, `e{1,2}_arousal_music_*`, `e{1,2}_med_mood_{mwtf,mwed,rt}_*`, `e{1,2}_med_arousal_{mwtf,mwed,rt}_*`.

### C4. Mood and arousal together serially mediate music's effects, mostly with mood entered first

- **Quote.** "Serial mediation effects were mostly confined to models where mood was entered first and arousal second and were consistent with the mood-arousal account of the impact of background music listening." (p. 1, Abstract). Discussion: "Importantly, the serial mediation effects of mood and arousal were mostly confined to models where mood was the first mediator and arousal the second. When arousal was the first mediator (and mood the second), the serial mediation effects were not significant in most cases. This suggests that when considering how mood and arousal may together mediate the effect of background music on attentional state and reaction time performance, the effects of mood precede those of arousal." (p. 15–16)
- **Plain language.** A chain music → better mood → higher alertness → outcome is supported for all three outcomes in both experiments, whereas the reverse chain (music → alertness → mood → outcome) mostly is not.
- **Estimand.** Unstandardised serial indirect effect X → M1 → M2 → Y (PROCESS serial model), in two orders: (mood, arousal) and (arousal, mood), for Y ∈ {MW vs TF, MW vs ED, RT}, in each experiment.
- **Population / design / unit.** As in C3.
- **Manipulation and measure vs construct.** As in C3. Mediator order is a modelling choice on concurrently measured items, not a measured temporal sequence.
- **Direction and scale.** Mood-first indirect effects in the same sign as the simple indirect effects. The one significant arousal-first effect (Exp 1, MW vs TF) is printed with the opposite sign to the mood-first effect.
- **Combination.** Pattern: mood-first serial IE CI excludes zero in all 6 cells (3 outcomes × 2 experiments) AND arousal-first serial IE non-significant in most of its 6 cells (reported: significant only for Exp 1 MW vs TF; the five non-significant models have no printed estimates).
- **Criterion.** 95% bootstrap CI excluding zero.
- **Targets.** `e{1,2}_ser_ma_{mwtf,mwed,rt}_*`, `e1_ser_am_mwtf_*`. No printed values exist for the five non-significant arousal-first models.

## Secondary claims

- **SC1. Music reduced false alarms in Experiment 2 only.** "showing that false alarms were lower in the music-present ... than in the music-absent condition" (p. 11); Exp 1 not significant (p. 10). Discussion: "and a decrease in false alarms in Experiment 2" (p. 15).
- **SC2. Task-focus is linked to faster RT than off-task states.** "task-focus states were linked to faster reaction times than mind-wandering or external-distraction states" (p. 15; results p. 10–11). Authors use this as validity evidence for the probe measure.
- **SC3. Task-focus is linked to more positive mood than off-task states.** "in both experiments task-focus states were linked to more positive mood than off-task external-distraction and mind-wandering states" (p. 15; results p. 12).
- **SC4. Task-focus is linked to the highest subjective arousal; mind-wandering to the lowest.** "task-focus states were linked to the highest arousal level, followed by external-distraction and mind-wandering states" (p. 15; results p. 12–13). (The task-focus vs external-distraction part is used as the "low-arousal" qualifier in C2.)
- **SC5. Music reduced mind-blanking in Experiment 1 but not Experiment 2** (p. 10). Not discussed as a finding.
- **SC6. Musical training did not interact with music P/A** (p. 4, both experiments; no statistics printed). **SC7.** Playlist tempo and lyricalness unrelated to outcomes in Exp 1; in Exp 2 tempo related to mind-wandering and lyrics to mind-blanking (p. 4–5).

## Authors' stated limitations and caveats (verbatim)

- "With regard to limitations of the current study, in this study only people who normally listen to music during attention-demanding tasks were included. ... This in-turn could have increased the possibility of finding a positive effect of the music in this study. Thus, the present results can only generalise to those individuals who use background music." (p. 16)
- "Nonetheless, this subjective measure of arousal was used as an exploratory measure in the present study given that research on the correlation between subjective arousal and physiological arousal responses to music do not always agree" (p. 6)
- "Although they were explicitly asked to start playing the music just before the music-present condition and to continuously play it throughout the music-present condition, but stop it for the music-absent condition, whether they followed these instructions was not otherwise checked during the task." (p. 7)
- "it might be that participants habituated to it rather than experiencing additional distractions in its presence." (p. 15, on the Experiment 2 noise)
- "although this hypothesis refers to music listening prior to task-performance. Studies extending the role of mood and arousal to specifically background music listening have shown mixed results" (p. 15)

## Data availability

- "The datasets obtained during, and/or analysed during, the current study are available on the Open Science Framework via https://osf.io/8u6bm/?view_only=6cb767fe69ea484982c5ed578423529e (https://doi.org/10.17605/OSF.IO/8U6BM)." (p. 16). No restriction or exemption is stated; no analysis code is mentioned. Mediation used the PROCESS macro v4.0 (software unnamed beyond PROCESS).

## Notes for the recode (observations, not interpretation)

- Exp 1 simple mediation by arousal on RT: the printed IE lies outside its own printed 95% CI and has the opposite sign to both limits (p. 13). Transcribed as printed (`e1_med_arousal_rt_ie`).
- Exp 1 arousal-first serial IE for MW vs TF is printed with the opposite sign to the mood-first serial IE and the simple IEs, yet is described as "Similarly" supporting serial mediation (p. 13).
- The Abstract and Discussion say mediation held "separately and together" in "both experiments"; the arousal-first serial models were non-significant in five of six cases (p. 13–14), so "together" rests on the mood-first order.
- All thought-probe models in each experiment share the same printed df; RT, mood and arousal models have fractional df. Counterbalancing split printed on p. 3 is given in the shared Design section and sums to the Experiment 1 N; no split is printed for Experiment 2.
- Time-on-task covariate: mentioned on p. 3 and p. 8 but absent from the per-model descriptions (p. 9–12).
