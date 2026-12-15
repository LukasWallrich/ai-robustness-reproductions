# Task and measure definitions

## Visual conjunction search

The task crosses alcoholic versus non-alcoholic targets with target present versus target absent within each participant. Beverage-specific blocks use beer among beer and lemonade distractors, lemonade among lemonade and beer, wine among wine and cola, or cola among cola and wine. Each participant sees four 32-trial randomised blocks. Each block has 16 trials with a target and 16 without. The correct response is a click on the target when it is present and a click on the surrounding black background when it is absent. The published dependent measure is correct-trial reaction time in seconds. See accepted manuscript pp. 7–10 and [OSF Supporting Information S2](https://osf.io/xjn85/).

The experimenter instructions code sex as 1 for male and 2 for female. The visual search counterbalance code is 1 for an alcoholic-first order and 2 for a non-alcoholic-first order. The task used a 1024 × 768 display. [OSF experimenter instructions](https://osf.io/ehfp8/).

The trial files use participant code (subID), stored beverage column, and within-block trial position. The block vector gives the presentation order. The four stim_b fields identify assigned stimulus filenames in each beverage block, including target and presence in the name. The Correct sheet of Box_Coordinates.xlsx maps filenames to expected response boxes. Match by basename after trimming whitespace and treating extension case consistently. The response_box array stores the recorded response box.

S1 describes the preprocessing rules for low task accuracy, abstinence, and inconsistent questionnaire responses. The accuracy rule uses a threshold of 50%, and abstinence is identified by an AUDIT score of zero. S1 also specifies fitting the four drinking-motive subscales separately. [OSF Supporting Information S1](https://osf.io/u7fdh/).

## Questionnaires

| Instrument | Item coding | Aggregate definition |
| --- | --- | --- |
| AUDIT | Ten integer items. Items 1–8 use 0–4 and items 9–10 use 0, 2, or 4. | Sum, 0–40. |
| ACQ-SF-R | Twelve integer items, 1–7. Items 3, 8, and 11 have reverse wording and are reverse-scored in the aggregate workbook. | Sum of scored items, 12–84. |
| DMQ-R SF | Twelve integer items, 1–5. Enhancement uses items 4, 5, and 10, social uses 1, 6, and 8, coping uses 2, 3, and 9, and conformity uses 7, 11, and 12. | In the released Analysis Data sheet, the fields labelled Coping and Conformity correspond to the means of the other named subscale’s questionnaire items. The workbook defines each subscale as the mean of its three items, on a 1–5 scale. A three-item sum would have a scale of 3–15. The accepted manuscript p. 10 pairs “mean frequency” with that sum-scale range. The raw DMQ total is the sum across all 12 items. |

The public [questionnaire form](https://osf.io/2ucvs/), the aggregate workbook's codebook, and S1 give the measure definitions. The aggregate alcohol attentional-bias field is non-alcoholic minus alcoholic RT.
