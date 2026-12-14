# Claims: Wald, Abraham, Pike & Galinsky (2024), *Psychological Science*, 35(11), 1287–1307

Page numbers are PDF pages of `intake/paper.pdf`, with the journal page in brackets (journal page = PDF page + 1286). Target IDs refer to `intake/targets.yaml`.

The paper has three focal claims, all stated in the abstract and repeated in the General Discussion:

1. Study 1 (field data): women with little political experience ran less often than men, and experience closed the gap.
2. Study 2 (experiment): the same pattern holds in a controlled experiment.
3. Study 2 (mechanism): the effect runs through self-confidence (self-expectations) more than through others' expectations.

No headline claim relies on restricted data. Both studies carry the Open Data badge (p. 17 [1303]), and the paper states no data-availability exemption.

---

## C1: Study 1. Low-experience women run less than men, and experience closes the gap

**Quotes**

- Abstract, p. 1 [1287]: "We used field analyses of 96 years of U.S. senator and governor elections to examine male and female politicians' propensity to run for higher political offices. As predicted, among those with little political experience, women were less likely than men to run for higher office, but experience closed this gender gap."
- Results, p. 8 [1294]: "The negative and significant coefficient on 'Female' reveals that among the potential candidates with the lowest experience, women were less likely than men to run for higher office." … "We found that the positive effect of experience was significantly larger for women than for men on average, as indicated by the statistically significant linear interaction term (Female × Experience; p = .012), consistent with our main arguments."
- Results, p. 9 [1295]: "we observed that the derivative values for women were significantly greater than for men during the first 9 years of experience, after which the derivatives were not statistically different by gender."
- General Discussion, p. 15 [1301]: "Across both our field political context (Study 1) and our experimental business context (Study 2), women were less likely to seek higher level opportunities than men at lower levels of experience, but there was no gender gap at higher levels of experience."

**Plain language.** Among sitting officeholders eligible to run for U.S. senator or governor, women early in their careers were less likely than men to run for the first time. Each extra year of experience raised the chance of running more for women than for men, so the gap disappeared with experience.

**Estimand.** The gender difference in the discrete-time hazard of a first run for higher office, and how that difference changes with years of experience. It is estimated as (a) the Female main effect, which with experience entering uncentred is the gender gap near the lowest experience, and (b) the Female × Experience interaction in a complementary log-log model. The model also includes Female × Experience², experience, experience², individual- and opportunity-level controls (current office, previous offices, Senate event, number of incumbents, number of opportunities, calendar year) and state fixed effects. Standard errors are clustered by individual.

**Population.** Sitting members of U.S. "risk-pool" offices (U.S. House, lieutenant governor, state attorney general, secretary of state), 1920–2016. There are 6,439 individuals (5,900 men, 539 women). Observations stop after a person's first run for senator or governor, and early-bird and lame-duck years are excluded.

**Design.** Observational field data, discrete-time event history. Not preregistered (p. 3 [1289]: "Study 1 was not preregistered").

**Unit and repetition.** Person-year election opportunities (25,646), with repeated opportunities per individual handled by clustered SEs.

**Measure against construct.**
- "Pursuing higher-level opportunities / ambition" is measured as actually becoming a general-election candidate for U.S. senator or governor in a year with an eligible election, coded 1 if the person ran in any election that year.
- "Experience" is measured as cumulative years in any risk-pool office (first year = 1). Gaps between offices are not counted.
- Gender is coded from public records (Female = 1).

**Direction and scale.**
- (a) Female coefficient < 0, on the cloglog (log cumulative hazard) scale.
- (b) Female × Experience coefficient > 0.
- Supporting evidence: in Table A1, the women-minus-men derivatives of the model with respect to experience are positive and significant in the early years. Fig. 3 shows predicted probabilities differing significantly only in about the first 5 years (no numeric values are printed for Fig. 3).

**How the parts combine.** All of the following:
- (a) a significant negative Female effect at low experience, and
- (b) a significantly larger positive experience effect for women (Female × Experience > 0).

The authors present the derivative comparison (Table A1) as the second of "two key tests of our core hypothesis" (p. 8 [1294]). It must show significantly larger derivatives for women at low experience, and no significant difference later. Gap closure ("became as likely to run as men") is read from overlapping CIs in Fig. 3 from about 6 years on. The authors' figures show no significant reversal at high experience, and the claim does not require one.

**Decision criterion.** Two-sided p < .05 (Table notes: \*p < .05, \*\*p < .01, \*\*\*p < .001). Table A1 note: "Two-sided t tests were used". They call .05 < p < .10 "marginally significant" (Female × Experience², p = .071). No multiplicity correction.

**Targets.**
- `s1_n_*` (sample sizes)
- `t2_m1_*` (Table 2, Model 1)
- `s1_text_fxe_p`, `s1_text_fxe2_p`
- `ta1_*` (Table A1, years 1–20)

## C2: Study 2. Experimentally, low experience reduces women's (not men's) decision to run, and high experience eliminates the gap

**Quotes**

- Abstract, p. 1 [1287]: "A preregistered experiment among U.S.-based adults replicated the field findings".
- Results, p. 14 [1300]: "More importantly—and replicating our findings from Study 1—there was a significant Experience Condition × Participant Gender interaction, F(1, 409) = 4.64, p = .032, ηp2 = .01 (see Fig. 4)."
- p. 14 [1300]: "These results replicate our findings from Study 1. Among participants in our low-experience condition, women were less likely to pursue the department head position than men. However, men and women were equally likely to pursue the opportunity when they had more experience."
- General Discussion, p. 15 [1301]: see the C1 General Discussion quote ("Across both … (Study 2) …").

**Plain language.** In a vignette experiment with employed U.S. adults, people told they had 3 years at their firm were less inclined to run for a new department-head role if they were women than if they were men. With 12 years, men and women did not differ. Experience raised women's willingness to run but not men's.

**Estimand.** The Experience condition × Participant gender interaction on willingness to run. Supporting parts:
- simple gender gaps within each experience condition
- simple effects of experience within each gender
- the preregistered focal contrast: low-experience women versus the other three cells

**Population.** Employed full-time U.S. MTurk workers aged 18–65 identifying as male or female. Final N = 413 (42.86% female). Low-experience condition n = 211, high-experience condition n = 202.

**Design.** Preregistered (AsPredicted #89126). Between-subjects 2 (experience: 3 vs 12 years; randomized) × 2 (participant gender; measured).

**Unit and repetition.** Participant, one observation each.

**Manipulation or measure against construct.**
- "Experience" is manipulated through the vignette's stated tenure at a consulting firm (3 vs 12 years).
- "Pursuing a higher-level position" has two measures: a continuous self-reported likelihood of running (1–5), and a binary yes/no "would you like to run". Both are hypothetical intentions in a vignette, not behaviour.

**Direction and scale.**
- Continuous: an interaction such that the low-versus-high experience difference is larger for women. Low-experience women score lower than low-experience men; high-experience women and men do not differ. Low-experience women score lower than the other three cells.
- Binary: the same pattern on the logit scale and in percentages choosing to run.

**How the parts combine.** The preregistration names two tests for every DV: (1) the 2 × 2 interaction, and (2) the low-experience-women-versus-rest contrast. The paper treats the claim as supported when, on the continuous measure, both (1) and (2) are significant in the predicted direction, alongside the simple-effects pattern (gap at low experience; no gap at high experience). On the binary measure the interaction is only "marginally significant" (p = .064), but the focal contrast and the low-experience gender gap are significant. The authors state that the binary results "paralleled" the continuous ones. The pattern they claim is therefore: a significant contrast on both DVs, a significant interaction on the primary continuous DV, and a gender gap at low but not high experience.

**Decision criterion.**
- Two-sided α = .05. They call .05 < p < .10 "marginal".
- ANOVA for continuous DVs and logistic regression for the binary DV, both as preregistered.
- The focal contrast t tests use non-integer (Welch-type) df.
- No multiplicity correction.

**Targets.**
- `s2_n_final`, `s2_pct_female`, `ta3_n_*`
- `s2c_*` (continuous DV)
- `s2b_*` (binary DV)

## C3: Study 2. Experience closes the gap by raising women's self-confidence (self-expectations), not their beliefs about others' expectations

**Quotes**

- Abstract, p. 1 [1287]: "A preregistered experiment among U.S.-based adults replicated the field findings and revealed that it was the increased self-confidence of experienced women that reduced the gender gap."
- Results, p. 15 [1301]: "Self-expectations of success emerged as a significant mediator, b = −0.16, 95% confidence interval (CI) = [−0.23, −0.09], z = −4.33, p < .001, but others' expectations was not a significant mediator, b = −0.03, 95% CI = [−0.06, 0.01], z = −1.34, p = .181. These results point to self-expectations as a key psychological process through which experience affects women's intentions to pursue higher ranking positions".
- General Discussion, p. 15 [1301]: "Study 2 found that women's self-expectations—more than their beliefs about others' expectations of their abilities—drove their decisions in our experiment."

**Plain language.** Low-experience women were less willing to run partly because they expected less success for themselves. What they thought colleagues expected did not carry a significant indirect effect once both were modelled together.

**Estimand.** The indirect effects of the contrast code (low-experience women = 1, other three cells = 0) on the binary decision to run. These run through two simultaneous mediators: the self-expectations composite (4 items, 1–5) and the others'-expectations composite (5 items, 1–5). Supporting results are the 2 × 2 ANOVAs and focal contrasts on each mediator.

**Population, design and unit.** As C2.

**Measure against construct.**
- "Self-confidence / self-expectations of success" is measured by four items on confidence that one would be well qualified, competent, have enough skills, and succeed (α = .94).
- "Others' expectations" is measured by five parallel colleague-perspective items plus a colleague-vote likelihood item (α = .95).
- The mediators are measured, not manipulated, and in counterbalanced order with the DV. The mediation is therefore observational within the experiment.

**Direction and scale.** The indirect effect via self-expectations is negative (low-experience women → lower self-expectations → less running), and its 95% bootstrap CI excludes 0. The indirect effect via others' expectations has a CI that includes 0 / is not significant. Scale: indirect-effect coefficient for the binary outcome, as printed (the paper does not state whether this is the logit or probability scale).

**How the parts combine.** A pattern: self-expectations is a significant mediator AND others' expectations is not. Supporting results:
- Low-experience women are lower than the other cells on self-expectations (the contrast is significant).
- The gender gap in self-expectations appears at low experience only.

Others' expectations also shows a significant focal contrast (p. 15 [1301]), and the self-expectations ANOVA interaction is not significant (p = .105). The claim therefore rests on the simultaneous mediation model. The preregistration also lists moderated-mediation models (experience as IV, gender as moderator), single-mediator models, and contrast-code mediation; the paper reports only the simultaneous contrast-code model.

**Decision criterion.** The 95% CI from 5,000 bootstrap resamples excludes zero. The z and p are also reported, with α = .05. The preregistration requires α > .70 before forming composites.

**Targets.**
- `s2_alpha_*`
- `s2o_*` (others' expectations)
- `s2s_*` (self-expectations)
- `s2m_*` (mediation)

---

## Secondary claims (no targets required)

- **SC1, Study 1 robustness (p. 10 [1296] and p. 11 [1297]):**
  - Without controls the interaction "remained significant (p = .005; see Table A2 in the Appendix)".
  - Limiting to ≤ 36 years of experience: "the linear interaction term between gender and experience remained significant; p = .020" (Table 2, Model 2).
  - Controlling for Gallup opinion: "the linear interaction between gender and experience remained significant; p = .025".
- **SC2, Gallup opinion (p. 11 [1297]):** "the interaction between gender and acceptance of female candidates was nonsignificant (p = .591), indicating that changing public opinion of female candidates did not affect women's propensity to run for higher office more than men's."
- **SC3, Childbearing age (p. 10 [1296], Table 3):** "including age as a covariate had little effect on the relationship between experience and running for office among women (Table 3, Model 2)". The model is women-only, with N = 1,743 observations from 512 women.
- **SC4, Logit specification (p. 6 [1292]; Supplement Table S1):** "our results were also robust to using a logit model". The supplement adds year fixed effects (S2), even years only (S3), and current House members with race control (S4). The supplement reports that in S4 "the interaction is no longer significant" (Supplement p. 14).
- **SC5, Descriptives (p. 6 [1292]):** "there was no overall gender difference in the rate of running for higher office pooling across levels of experience" (Table 1, p = .778).
- **SC6, Experience and men (p. 15 [1301]):** "experience affected only the decisions of women, but it affected the expectations of success of both men and women."
- **SC7, Footnote 7 (p. 18 [1304]):** the gender × risk-pool office interactions "were not significant (ps > .379.)".

## Stated limitations (verbatim)

- p. 3 [1289]: "Because this field study cannot establish causality, fully eliminate demand-side barriers, provide direct evidence of psychological mechanisms, or offer generalizability outside of politics, we also conducted a preregistered experiment."
- p. 18 [1304], note 3: "We acknowledge, however, that this method has limitations: It could still be the case that these similarly situated women and men faced differential barriers when running for higher office."
- p. 6 [1292]: "caution should be used in interpreting the results at the highest levels of experience because only 19% of the observations in our overall data had more than 14 years of experience, and no woman with more than 20 years of experience ran for higher office."
- p. 9 [1295]: "This may be because there were fewer observations—particularly of women—at these higher levels of experience, making it challenging to draw definitive conclusions about the meaningfulness of this reversal pattern."
- p. 10 [1296]: "Comprehensive date-of-birth data were unavailable for all of our risk-pool members" … "We were able to collect the year of birth for 95% (n = 512) of the female officeholders in our data set. The remaining risk-pool members were excluded from the age-related robustness checks." … "One limitation of these analyses is that the typical age of childbearing has changed over the time period we analyzed".
- p. 11 [1297]: "Although we were unable to fully account for possible demand-side barriers, we note that these factors would have to differ not only by gender but also by career stage to explain our results."
- p. 16 [1302]: "This would be especially valuable given that our experimental design relied on a hypothetical context that may have obscured the full role of others' expectations."
- p. 16 [1302]: "it is possible that there is some degree of survivorship bias in why women with more experience become more likely to run".
- p. 18 [1304], note 11: "This method would treat any individuals who have the exact same full name as part of the same cluster".
- p. 16 [1302]: "it is also possible that our findings can be attributed to men's overconfidence at low levels of experience".

## Data availability

- p. 3 [1289]: "All data, materials, and analyses can be found on the OSF at https://osf.io/w8e35/?view_only=e7257f621e7c4b50b4032efd667d0db1."
- p. 17 [1303]: the article "has received the badges for Open Data, Open Materials, and Preregistration".
- The paper states no data-availability exemption.

## Transcription notes

- Thousands separators are dropped in counts (for example, "25,646" is transcribed as `25646`).
- `*_pstar` targets record the threshold implied by the printed significance stars, using the table's star legend.
- `s1_text_fxe2_p` was printed as "p = .071" and is transcribed as `.071`.
- Low-experience women's means and SDs are printed twice on each of pp. 14–15, in the simple-effects and focal-contrast sentences. Each printing has its own ID.
