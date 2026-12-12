# Claims: Heiserman & Simpson (2023), *Nature Human Behaviour*

"Discrimination reduces work effort of those who are disadvantaged and those who are advantaged by it" (https://doi.org/10.1038/s41562-023-01703-9).

Page numbers are PDF pages of `intake/paper.pdf` (p. 1 = first article page, which carries the abstract). Supplement pages are given as PDF page of `intake/supplement.pdf` with the printed page number in brackets, e.g. "SI p. 15 [14]".

## Design overview (shared by C1–C3)

- Five online experiments (Studies 1–5) with a three-arm between-participants manipulation. Participants were always "Blue" employees and were randomly assigned to a manager who had no preference (control), preferred Red employees (disadvantaged) or preferred Blue employees (advantaged). A manager would award one bonus.
- Samples: Studies 1 and 3 are university students; Studies 2, 4 and 5 are mTurk (CloudResearch). Table 1 (p. 3): analytic N per study, total analytic N stated as 1,041 (pp. 2, 4).
- Effort outcome: Studies 1–2 use a "stated effort" task (tokens contributed out of 10). Studies 3–5 use a "real effort" task (number of number searches attempted, max 30), analysed as the natural log of attempts. Within each study, effort is standardized with the pooled within-study SD (p. 8).
- Study 5 crosses the condition with a category-size manipulation (minority/majority in a four-person workplace); this is pooled over for the main analyses (p. 3; SI p. 37–38 [36–37]).
- Unit and repetition: one effort score per participant; no repeated measures.
- Models: OLS per study, with condition as a categorical variable and no covariates; mixed models with a random intercept for study ID when pooling; a "mini meta-analysis" of Cohen's d across Studies 1–5 following Goh, Hall & Rosenthal (2016), done in an Excel spreadsheet (p. 8; Reporting Summary p. 10).
- Decision criterion: "All analyses used two-tailed tests" (p. 8). The SI tables mark significance at p < .05 ("significant p values (<.05) also bold", e.g. SI p. 15 [14]). No multiple-comparison correction is stated anywhere.

## Focal claims

### C1: Discrimination reduces work effort of both disadvantaged and advantaged workers (H2, H3 first part)

- Quote (p. 1, abstract): "Together, these studies show that when supervised by a manager with a discriminatory preference, both disadvantaged and advantaged workers reduce their work effort relative to a control condition where the manager is not discriminatory."
- Supporting quote (p. 4): "The mini meta-analysis shows strong support for Hypotheses 2 and 3. Across studies, being disadvantaged by discrimination tended to reduce effort by about half a standard deviation (disadvantaged versus control: …), while being advantaged tended to reduce effort by a smaller amount, about a quarter of a standard deviation (advantaged versus control: …)".
- Title (p. 1): "Discrimination reduces work effort of those who are disadvantaged and those who are advantaged by it".
- Hypotheses (p. 2): H2, "Individuals disadvantaged by a manager's discriminatory preferences will have lower work effort than individuals with unbiased managers." H3 (first part), "Individuals advantaged by a manager's discriminatory preferences will have lower work effort than individuals with unbiased managers".
- Plain language: compared with workers whose manager is unbiased, workers whose manager is biased against them put in less effort, and so do workers whose manager is biased in their favour.
- Estimand: the standardized mean difference (Cohen's d) in work effort, (i) disadvantaged minus control and (ii) advantaged minus control, pooled over Studies 1–5 by mini meta-analysis.
- Population: US university students and mTurk workers who passed attention, bot, comprehension and manipulation checks.
- Design: randomized between-participants experiment, replicated five times. Unit: participant. Repetition: one effort score per participant.
- Manipulation vs construct: the construct is "discrimination" by a manager who controls rewards. It is operationalized as an overt, stated preference of a fictitious manager for an arbitrary category (Red vs Blue) when awarding a single bonus. Effort is measured either as tokens contributed (stated effort, Studies 1–2) or as number-search attempts (real effort, Studies 3–5, log-transformed).
- Direction and scale: both contrasts are negative (less effort), in within-study standardized units (d).
- Combination: all. Both cells (disadvantaged vs control and advantaged vs control) must show reduced effort.
- Authors' criterion: a two-tailed meta-analytic test at α = .05 for each contrast, with no correction. The authors rely on the pooled meta-analysis because single studies were underpowered for the advantaged contrast (p. 4; p. 7). They also cite the consistent rank order of condition means across all five studies (p. 4; p. 6).
- Printed values: meta-analysis d, 95% CI and P for both contrasts (p. 4); meta-analysis P labels in Fig. 2 (p. 5); per-study P labels in Fig. 2 (p. 5); analytic N (pp. 2, 3, 4, 5).

### C2: The effort reduction is larger for disadvantaged than for advantaged workers (H3 second part)

- Quote (p. 1, abstract): "The negative effect of discrimination is larger for those disadvantaged by it."
- Hypothesis (p. 2): H3 (second part), advantaged individuals will have "greater work effort than individuals who are disadvantaged by a manager's discriminatory preferences."
- Supporting quotes: p. 4, "disadvantaged versus advantaged: P < 0.001, d = −0.25, 95% CI: (−0.43, −0.12)". p. 5, Discussion: "the effect of disadvantage was 'medium' (ds ≈ 0.50), while the effect of advantage was 'small' (ds ≈ 0.30)."
- Plain language: under a biased manager, disfavoured workers cut their effort more than favoured workers do.
- Estimand: the standardized mean difference in effort, disadvantaged minus advantaged, pooled over Studies 1–5 by mini meta-analysis.
- Population, design, unit, repetition and measures: as C1.
- Direction and scale: negative d (disadvantaged below advantaged), standardized units.
- Combination: a single cell (disadvantaged vs advantaged). The authors also present the ordering control > advantaged > disadvantaged as a pattern.
- Authors' criterion: a two-tailed meta-analytic test at α = .05, with no correction.
- Printed values: meta-analysis d, CI and P (p. 4), and the approximate effect sizes in the Discussion (p. 5).

### C3: The effects of discrimination on effort are mediated by a perceived decoupling of effort and reward

- Quote (p. 1, abstract): "These effects are mediated by employees' beliefs about how strongly work will impact their chances of reward."
- Supporting quote (p. 4): "A higher effort–reward slope was associated with more effort, … As shown in Fig. 3, this effect accounted for three-quarters (76.8%) of the effect of advantage on effort and nearly half (43.2%) of the effect of disadvantage on effort."
- Prediction (p. 2): "We also expect that participants' expectations of rewards (H1) will partially explain, or mediate, the effects of conditions on differences in work effort (H2 and H3)."
- First-stage quote (p. 3): "In Study 2, both advantaged and disadvantaged participants thought that contributing two additional tokens would increase their chance of receiving the bonus by less than what control participants thought (…). Likewise, in Studies 3–5, … advantaged and disadvantaged participants thought that an additional increment of effort would have a lower impact on their chance of receiving the bonus than control participants did".
- Plain language: favoured and disfavoured workers both come to believe that extra effort barely changes their chance of a reward, and this belief accounts for a large share of their reduced effort.
- Estimand: the indirect effect of each condition (advantaged vs control; disadvantaged vs control) on standardized effort through the standardized "effort–reward slope", and the proportion mediated. These come from a KHB decomposition (reduced model vs full model, condition coefficients) in Studies 2–5 pooled. The mediator is the mean increase in the stated bonus likelihood per one-step increase in effort or performance, standardized within study (p. 7).
- Population: Studies 2–5 (Study 1 did not measure bonus expectations).
- Design: the mediator is measured after the manipulation and before the effort task. This is observational with respect to the mediator, since the mediator was not manipulated.
- Manipulation vs construct: the construct is "coupling" of effort and reward. It is measured as the average step increase in the self-reported likelihood of the bonus: rated 1–5 across six token levels in Study 2, and 0–100% across five relative-performance levels in Studies 3–5 (p. 7).
- Direction and scale: (a) both condition effects on the slope are negative; (b) the slope is positively associated with effort; (c) the indirect effects are negative, with the condition effects attenuated in the full model. Percent mediated is on a 0–100 scale.
- Combination: all. Mediation must hold for both the advantaged and the disadvantaged contrast. The authors' prediction is partial mediation ("partially explain").
- Authors' criterion: not stated beyond two-tailed tests (p. 8). The SI reports a KHB "Difference" (indirect effect) test with p values, and percent mediated (SI p. 25 [24], Table S15). The main text reports the slope→effort β tests and percent mediated; Fig. 3 reports P for the reduced-model and full-model condition effects.
- Method details (p. 8): "Mediation analyses used the 'khb' package in Stata 14.2." The KHB models are OLS without study random effects; a mixed-model replication is in SI p. 27 [26], Table S17. The mediation was not preregistered (SI p. 41 [40]).
- Printed values: condition effects on the effort–reward slope (p. 3); β for slope → effort for Study 2 and Studies 3–5 (p. 4); percent mediated (p. 4); Fig. 3 P labels and N (p. 5).

### C4: The effort differential produces a self-fulfilling prophecy, with managers judging the advantaged category more competent and deserving (H4, Study 6)

- Quote (p. 1, abstract): "We then demonstrate that the relatively greater effort of advantaged—versus disadvantaged—workers in discriminatory organizations leads to a self-fulfilling prophecy: when faced with this effort differential, managers (N = 119) who did not have a priori discriminatory attitudes judged the advantaged category as more competent and deserving of workplace advancement than the disadvantaged category."
- Hypothesis (p. 2): H4, "Given greater effort by the advantaged than the disadvantaged, managers will evaluate the advantaged category as more competent and prefer them over the disadvantaged category for work opportunities and advancement."
- Supporting quote (p. 5): "As shown in Fig. 4, managers strongly preferred the advantaged category. They thought that members of the advantaged category were warmer (…) and much more competent (…) than members of the disadvantaged category. Further, they strongly preferred to hire (…), work with (…) and promote or give bonuses to (…) members of the advantaged category."
- Plain language: managers who are told only that one arbitrary group works 12% more than another rate that group as warmer and more competent, and prefer to hire, work with and promote its members.
- Estimand: the mean of each bipolar preference item (recoded −3 to +3, where 0 means indifference and positive values favour the harder-working, "advantaged" category), tested against 0.
- Population: mTurk participants with management experience (Study 6; 119 recruited, 107 analysed).
- Design: single-group vignette study (no control group). The colour of the harder-working category was randomized. The "12%" stimulus was derived from Study 4's advantaged vs disadvantaged conditions (pp. 5, 8). Unit: participant; one response per item.
- Measures vs construct: competence (6 items, α = 0.88) and warmth (6 items, α = 0.90) stereotype indices, plus single items for preference to work with, promote/give a bonus to, and hire, all on 1–7 bipolar scales (p. 8). "Work outcomes" in Fig. 4 is the mean of the three preference items. "Deserving of workplace advancement" corresponds to the hire, work-with and promote/bonus items.
- Direction and scale: means greater than 0 (favouring the advantaged category) on the −3 to +3 scale.
- Combination: the abstract headline names competence and deservingness of advancement. The authors present warmth, competence, hire, work with and promote/bonus as all supporting H4, which reads as all.
- Authors' criterion: two-sided single-sample t-tests against 0 (p. 6, Fig. 4 caption; p. 8), α = .05, no correction stated.
- Abstract caveat: "who did not have a priori discriminatory attitudes" is an interpretive premise. It is not measured; the manipulation used arbitrary categories.
- Printed values: t-test df, P, b (mean) and 95% CI for five outcomes (p. 5); Fig. 4 P labels and N (p. 6); recruitment and analytic N (pp. 1, 3, 8); the 12% stimulus statistic (pp. 5, 8).

## Secondary claims (no targets required)

- SC1 (H1, reward expectations; p. 3): "We found strong support for Hypothesis 1. … Across studies, advantaged participants expected a higher chance of reward, and disadvantaged participants expected a lower chance of reward, than control participants." Printed: Study 2 control mean = 2.38, advantaged b = 0.43, disadvantaged b = −0.59; Studies 3–5 pooled control mean = 49.29, advantaged b = 15.20, disadvantaged b = −14.23 (p. 3). These are bonus levels averaged across effort levels. The slope (coupling) part of H1 is targeted under C3.
- SC2 (work quality; p. 4): "Discrimination only affected the amount of work participants put in, not the quality of that work. The percentage of number searches that participants answered correctly did not consistently differ across conditions".
- SC3 (rank order across studies; p. 4): "In all five studies, the rank-order of conditions was as predicted: control participants worked the most, advantaged participants worked less and disadvantaged participants worked the least." The per-study Fig. 2 P labels are listed as C1 targets because they test the same contrasts study by study.
- SC4 (category size; p. 3): "numerical majority/minority status affected expectations of reward but did not affect work effort." (Study 5; SI p. 37–40 [36–39]).
- SC5 (open-ended responses; p. 5): "about half (48%) of the participants expressed at least some caution … Nevertheless, nearly four in five (78%) said they could identify Red and Blue types in the workplace".

## Authors' stated limitations

- p. 2: "Although this approach sacrifices some external validity and generalizability for internal validity, a long tradition of laboratory experimentation … has yielded theories that generalize well (albeit imperfectly) to field studies in organizational research".
- p. 4: "due to practical constraints we designed studies 4 and 5 with sufficient power to reliably detect the effect of disadvantage compared to the control condition, but these studies lacked the same statistical power for the smaller contrasts (that is, between advantaged and the control, and between advantaged and disadvantaged)."
- p. 4: "Model choice and variable transformations also mattered: for individual studies, models using raw number search counts and negative binomial models were less likely to find statistical significance for the smaller contrasts".
- p. 6: "First, several of our studies had smaller samples. As a result, the smaller contrasts (for example, between advantaged and control participants) were not consistently statistically significant."
- p. 6: "Second, we studied discrimination on the basis of an arbitrary and novel characteristic." and "different forms of discrimination and inequality, such as those based on gender versus race versus disability, operate in distinct ways that are not fully captured by a single set of studies or a single aspect of identity".
- p. 6: "while our participants knew they faced a discriminatory manager, discrimination in real-world organizations is often more subtle" … "unlike the 'one-shot' nature of our study, employees of real-world organizations interact repeatedly with managers" … "However, this is an open question that should be answered by future research."
- p. 6: "Finally, managers in Study 6 were given little information about two clearly defined groups, but actual managers must make more complex judgments about more diverse groups."
- p. 7: "these studies were underpowered for those smaller contrasts involving the advantaged condition. … Budgetary constraints prevented us from fielding individual experiments large enough to reliably detect these smaller effects".
- Preregistration departures (SI p. 30 [29], p. 41 [40]): log-transformed OLS replaced the preregistered ANOVA/OLS/Poisson approach after review. The mini meta-analysis and the mediation analysis were not preregistered. Only Studies 4 and 5 were preregistered (p. 3).

## Data availability

- p. 8: "Data and replication code for all studies are available online at https://doi.org/10.17605/OSF.IO/WY7NR."
- Reporting Summary (p. 10): "Data are available at DOI 10.17605/OSF.IO/WY7NR in a file combining data from all six studies and a separate file for the manager survey." Software (p. 10): "Data were analyzed in Stata 14.2. Mini meta analysis was conducted in an Excel spreadsheet adapted from Goh et al's materials."
- No data-availability exemption or restriction is stated. The Methods say the meta-analysis spreadsheet is included in the Supplementary Information (p. 8), but the supplement PDF in this packet contains no spreadsheet.

## Transcription and consistency notes (for reconciliation)

- p. 5: the Study 6 means for competence, hire, work with and promote/bonus are printed as "b = 0.1.08", "b = 0.1.67", "b = 0.1.42" and "b = 0.1.69", which are not well-formed numbers. Extract B records them as 1.08, 1.67, 1.42 and 1.69 (2 decimals). This matches the CIs on the same page and SI Tables 24–25 (SI p. 42–43 [41–42]).
- The analytic N differs between printed locations: the text gives 1,041 (pp. 2, 4) and the Fig. 2 caption gives mini meta-analysis N = 1,042 (p. 5). Study 1 analytic N is 101 in Table 1 (p. 3) and 102 in the Fig. 2 caption (p. 5).
- The abstract total N = 1,184 (p. 1). Table 1 totals for Studies 1–5 sum to 1,183, and Methods reports 142 exclusions (12%, p. 7).
- Fig. 3 caption gives N = 844 (p. 5), while the text says the mediation pools Studies 2–5 (p. 4) and reports d.f. = 936 for Studies 3–5. Table 1 analytic Ns sum to 844 for Studies 3–5 and 940 for Studies 2–5.
- The meta-analysis disadvantaged vs advantaged d = −0.25 (p. 4). In SI Table 8 the log-transformed meta-analysis row gives −.27 and the square-root row gives −.25 (SI p. 15 [14]). The printed CI (−0.43, −0.12) is not symmetric around −0.25.
- The Discussion gives approximate effect sizes "ds ≈ 0.50" and "ds ≈ 0.30" (p. 5), against the meta-analytic −0.49 and −0.23 (p. 4). Extract B records the unsigned printed magnitudes.
- p. 3: the Studies 3–5 slope analysis reports d.f. = 840 and prints an s.e. (0.55) only for the advantaged contrast.
