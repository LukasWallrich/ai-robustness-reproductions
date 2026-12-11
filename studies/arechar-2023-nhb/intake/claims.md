# Focal claims — Arechar et al. (2023), *Nature Human Behaviour* 7, 1502–1513

**Page convention.** Main-paper pages are PDF pages of `intake/paper.pdf` (journal page = PDF page + 1501; e.g. PDF p. 3 = journal p. 1504). Supplement pages are PDF pages of `intake/supplement.pdf` (printed page number = PDF page − 1; e.g. Table S7 is on PDF p. 25, printed p. 24).

**Claim structure.** The abstract makes four headline statements, one per sentence; the claims below follow that structure. C1 and C3 each have two parts (marked (a) and (b)), which the plan may split into `C1-A`/`C1-B` and `C3-A`/`C3-B`.

**Shared design (all claims).** Online survey experiment, 16 countries, convenience samples of social media users recruited via Lucid, quota-matched to national age and sex distributions; fielded 22 February–25 April 2021. Each participant saw 20 COVID-19 headlines (10 true, 10 false), randomly sampled from 45 (30 false, 15 true), and was randomized to one of four between-subject conditions: Accuracy (rate accuracy, 6-point scale), Sharing (rate sharing likelihood, 6-point scale), Prompt (rate one unrelated non-COVID headline's accuracy, then the Sharing task), Tips (four digital literacy tips, then the Sharing task). Unit of observation: headline rating (repeated measures: up to 20 ratings per participant; ratings are crossed with headlines). Figures place ratings on a 0–1 scale (Fig. 2, Fig. 3 caption: "percentage point increase in truth discernment"). Analysis: per country, a rating-level linear regression with two-way robust standard errors clustered on participant and headline; country estimates then pooled with a random-effects meta-analysis (pre-registration, Supplement PDF p. 3; main text PDF pp. 3–5).

**Decision criterion (all claims, as stated by the authors).** The main text reports two-sided meta-analytic *z* tests and *P* values and calls results "significant" without stating an alpha. The only explicit threshold is in Supplementary Table S7 (Supplement PDF p. 25): "P-values in brackets (two-sided test). The numbers in gray depict values where the p-value is greater than .05." For the individual-difference analyses (C1, C2), the authors add a non-pre-registered robustness criterion (PDF p. 3): "All results shown in Fig. 3 and discussed in the associated text are robust to correcting for having conducted 20 multiple comparisons, using either the Bonferroni or Holm–Bonferroni correction methods (we did not pre-register that we would correct for multiple comparisons in these analyses, but did so as a robustness check)." No Bayes factor cutoff, equivalence margin or smallest effect size of interest is stated. The crowd analysis (C4) has no inferential test; its criterion is the descriptive AUC thresholds quoted in the claim.

---

## C1 — Analytic cognitive style and accuracy motivations predict better truth discernment in every country

**Quote (abstract, PDF p. 1):** "In every country, participants with a more analytic cognitive style and stronger accuracy-related motivations were better at discerning truth from falsehood"

**Supporting quotes.**
- PDF p. 3: "We find a remarkably robust positive association between analytic thinking and truth discernment (Fig. 3): In every country, participants with a more analytic cognitive style were better able to discern truth from falsehood (interaction with headline veracity: self-report, meta-analytic b = …; CRT, meta-analytic b = …)."
- PDF pp. 3–4: "In all countries, truth discernment was higher for participants who reported placing more importance on accuracy in the context of social media sharing (meta-analytic b = …) and who felt political opinions should be based on evidence and arguments more than what their party says (meta-analytic b = …)."
- Conclusion, PDF p. 8: "we found consistent evidence that analytic thinking, accuracy motivations and support for democracy were associated with a greater ability to discern truth from falsehood"

**Plain-language claim.** People who think more analytically, and people who care more about accuracy, are better at telling true from false COVID-19 headlines, and this holds in each of the 16 countries.

- **Estimand.** The coefficient on headline veracity × z-scored individual difference, predicting perceived accuracy: the change in truth discernment (mean accuracy rating of true minus false headlines, 0–1 scale) per one-SD increase in the individual difference. Estimated per country and pooled as a random-effects meta-analytic mean.
- **Population.** Social media users in 16 countries (convenience samples, age- and sex-quota-matched).
- **Design and sample.** Correlational, using the Accuracy condition only (Fig. 3 caption: participants and ratings counts printed). Rating-level linear regression per country; covariates: age, sex, education, socio-economic status, their interactions with veracity, and quadratic terms for age and SES; two-way clustered robust SEs (participant, headline). Random-effects meta-analysis across 16 countries.
- **Unit and repetition.** Headline rating, nested in participants and crossed with headlines; up to 20 ratings per participant.
- **Measures against constructs.**
  - (a) *Analytic cognitive style*: (i) self-reported preference for analytic thinking ("Preference for thinking"); (ii) three-item Cognitive Reflection Test score ("Thinking performance"). CRT is the only individual difference the pre-registration names (Supplement PDF p. 3).
  - (b) *Accuracy-related motivations*: (i) self-rated importance of sharing only accurate content on social media ("Importance of accuracy"); (ii) agreement that political opinions should rest on evidence and arguments rather than party cues ("Evidence over cues"). Both measures are post hoc (PDF p. 3: "The other 19 individual differences we investigate were not pre-registered, and thus those analyses should be considered post hoc.").
  - *Truth discernment*: accuracy rating of true headlines minus false headlines, captured by the veracity interaction.
- **Direction and scale.** Positive interaction coefficients; units are change in discernment on the 0–1 rating scale per SD.
- **How the parts combine.** All four measures: each meta-analytic interaction is positive and significant. The "in every country" wording adds that each country's estimate is positive; per-country estimates are shown only graphically (Fig. 3 small dots; Supplementary Fig. S5a, Supplement PDF p. 23), with no printed numbers.
- **Authors' criterion.** Significance of the meta-analytic *z* test (two-sided; .05 implied, explicit only in Table S7), robust to Bonferroni / Holm–Bonferroni correction across 20 individual differences.

## C2 — Valuing democracy predicts better, and individual responsibility predicts worse, truth discernment

**Quote (abstract, PDF p. 1):** "valuing democracy was also associated with greater truth discernment, whereas endorsement of individual responsibility over government support was negatively associated with truth discernment in most countries."

**Supporting quote (PDF p. 4):** "Valuing democracy was associated with higher truth discernment in all countries (meta-analytic b = …), and endorsement of individual responsibility over government support was associated with worse truth discernment in most countries (meta-analytic b = …)."

**Plain-language claim.** People who place more value on democracy are better at telling true from false headlines (in all countries); people who favour individual responsibility over government support are worse at it (in most countries).

- **Estimand, population, design, unit and repetition.** As C1 (Accuracy condition; veracity × z-scored measure interaction; demographic controls; per-country regressions pooled by random-effects meta-analysis).
- **Measures against constructs.** Two World Values Survey items on government policy: (a) importance of living in a democratically governed country ("Importance of democracy"); (b) individual responsibility versus government responsibility for provision ("Individual responsibility"). Both are post hoc.
- **Direction and scale.** (a) positive; (b) negative; same units as C1.
- **How the parts combine.** Both: democracy interaction positive and significant, and individual-responsibility interaction negative and significant (meta-analytic). Country-level qualifiers ("all countries" for democracy, "most countries" for individual responsibility) rest on graphical per-country estimates only (Fig. 3; Supplementary Fig. S5a).
- **Authors' criterion.** As C1.
- **Note on printed signs.** For individual responsibility, the printed *z* is unsigned while *b* and the CI are negative; the target transcription keeps the printed form.

## C3 — An accuracy prompt and minimal digital literacy tips improve the veracity of what people intend to share

**Quote (abstract, PDF p. 1):** "Subtly prompting people to think about accuracy had a generally positive effect on the veracity of news that people were willing to share across countries, as did minimal digital literacy tips."

**Supporting quotes.**
- PDF p. 5: "As predicted, we found that the Prompt condition increased sharing discernment relative to the baseline Sharing condition (meta-analytic estimate, b = …; Fig. 5a), primarily by reducing sharing intentions for false headlines (Supplementary Fig. 11). There was significant variation across countries in the magnitude of this effect (χ2 = …)"
- PDF p. 5: "As expected, sharing discernment was higher in the Tips condition compared with the baseline Sharing condition (meta-analytic estimate, b = …; Fig. 5d). Although this effect was smaller than the accuracy prompt effect, the magnitude of the Tips effect (in contrast to the Prompt) did not significantly vary across countries (χ2 = …)"
- Conclusion, PDF p. 8: "Our observation that the effectiveness of anti-misinformation interventions developed in the United States generalizes broadly across countries is particularly encouraging."

**Plain-language claim.** Compared with people who just rated how likely they were to share headlines, people who first rated one unrelated headline's accuracy (a) and people who first read four digital literacy tips (b) were more discerning in what they would share: they favoured true over false headlines more, on average across countries.

- **Estimand.** Difference in sharing discernment (mean sharing intention for true minus false headlines) between the treatment condition (Prompt or Tips) and the Sharing (control) condition; pre-registered as the veracity × condition interaction (b6 for Prompt, b7 for Tips) in a per-country linear regression of sharing on veracity, condition dummies and their interactions, then pooled by random-effects meta-analysis (Supplement PDF p. 3). The figures express the effect as mean per cent change in sharing discernment relative to the Sharing condition (Fig. 5a, 5d captions). The main text does not state which scale the printed meta-analytic *b* is on.
- **Population.** As above.
- **Design.** Randomized between-subject experiment; no demographic controls ("because participants are randomized to conditions, our analyses of these experiment effects do not include demographic controls", PDF p. 5). Fig. 5 caption gives the participant and rating counts.
- **Unit and repetition.** Headline rating (sharing intention), up to 20 per participant; two-way clustered SEs.
- **Manipulation against construct.** (a) *Accuracy prompt* (shifting attention to accuracy): rate the accuracy of one non-COVID headline drawn from four. (b) *Digital literacy tips*: four tips excerpted from a Facebook intervention. *Outcome construct*: "veracity of news that people were willing to share" = sharing discernment on a 6-point sharing-likelihood scale.
- **Direction and scale.** Positive effect on sharing discernment.
- **How the parts combine.** Both: each meta-analytic effect positive and significant. "Generally positive … across countries": the Prompt effect is heterogeneous across countries (printed χ², *P*, *I*²); the Tips effect is not significantly heterogeneous. Per-country estimates are shown only in Fig. 5a/5d.
- **Authors' criterion.** Significance of the meta-analytic *z* test (two-sided; alpha not stated in the main text); Cochran's χ² test and *I*² for heterogeneity.

## C4 — Aggregated layperson ratings ("wisdom of crowds") distinguish true from false headlines with high accuracy in all countries

**Quote (abstract, PDF p. 1):** "Finally, aggregating the ratings of our non-expert participants was able to differentiate true from false headlines with high accuracy in all countries via the 'wisdom of crowds'."

**Supporting quote (PDF p. 8):** "We find that, in almost all countries, as few as 15 ratings per headline are enough to differentiate true from false headlines over 90% of the time; and in all countries, 10 ratings per headline enabled differentiation over 80% of the time (Fig. 6)."

**Plain-language claim.** Averaging the accuracy ratings of a small group of ordinary participants identifies which headlines are true and which are false with high accuracy, in every country.

- **Estimand.** Per country and crowd size *k*, the area under the ROC curve (AUC) when the mean accuracy rating of *k* randomly sampled laypeople per headline is used to predict each headline's true/false status across the 45 headlines; averaged over 1,000 bootstrap draws per *k* (*k* = 1…50) (Supplementary Section 1.4, Supplement PDF p. 11).
- **Population and design.** Accuracy-condition ratings, per country; descriptive resampling, not pre-registered (PDF p. 8: "which was not pre-registered but is identical to the procedure used in previous work").
- **Unit and repetition.** Headline (45 per country), with crowds resampled with replacement independently per headline.
- **Measure against construct.** "High accuracy" = AUC against the researchers' true/false classification of headlines (sourced from fact-checkers and the WHO).
- **Direction and scale.** AUC on 0–1 (printed as percentages in the text), higher is better; claim concerns exceeding thresholds at given crowd sizes.
- **How the parts combine.** Two descriptive conditions: (i) at the smaller crowd size quoted, AUC exceeds the lower threshold in all 16 countries; (ii) at the larger crowd size quoted, AUC exceeds the higher threshold in almost all countries. Per-country AUC curves appear only in Fig. 6 (no printed values).
- **Authors' criterion.** The printed AUC thresholds and crowd sizes; no inferential test.

---

## Secondary claims (no targets required)

- **SC1 — Sharing is less discerning than accuracy judgements.** PDF p. 5: "In all countries, the difference between true and false headlines was greater for accuracy judgements than sharing intentions—that is, people were less discerning when deciding what to share than they were in judging accuracy (Fig. 4)." Pre-registered Question 1 (b5). Conclusion, PDF p. 8: "In all countries, we found (at least some) evidence that people share news they would be able to identify as false if asked."
- **SC2 — The Prompt works through attention to accuracy.** PDF p. 5: "the magnitude of the prompt effect across countries is strongly positively correlated (r(14) = …; Fig. 5b) with the disconnect between truth and sharing discernment"; and across headlines "(r(43) = …; Fig. 5c)".
- **SC3 — Other individual-difference correlates of truth discernment.** Attentiveness and college degree (positive; PDF p. 3); belief in God (negative, "in most countries", PDF p. 4; repeated in the Conclusion, PDF p. 8); generalized trust (no significant association, PDF p. 4); income equality and moral relativism (mixed, PDF p. 4); demographics (PDF p. 4); COVID-19 vaccination intentions and vaccination norm (positive, PDF p. 4).
- **SC4 — Country-level predictors of discernment and of moderation.** PDF p. 3: participants from countries that are more individualistic, have more open political systems and lower power distance show higher truth discernment (exploratory); PDF p. 4 and Supplementary Table 6c: country-level moderation of individual-difference associations (exploratory).
- **SC5 — No individual-difference moderation of intervention effects.** PDF p. 5: "we find little evidence of any individual differences that robustly moderate the treatment effect (Supplementary Fig. 12)"; PDF p. 5: Tips effect "not significantly moderated by any of the individual differences we considered".
- **SC6 — Tips rated more helpful than the Prompt.** PDF p. 5: "the tips were rated as substantially more helpful than the prompt in all countries (meta-analytic estimate: b = …)"; PDF p. 7: most participants neutral or positive about both interventions.

## Authors' stated limitations

- **Sampling (PDF p. 2):** "Although our participants were not truly representative of the populations of their respective countries (for example, our participants tended to be more educated than the general population in some countries) … we do not know how closely representative our sample is of the relevant social media users in each country".
- **Sampling (PDF p. 9):** "A limitation of our study, of course, is that we used convenience samples in every country. Although they were quota-matched on the basis of age and sex, these samples were not fully representative of the general populations of their respective countries, or of social media users in their respective countries … Of particular potential concern, the education levels sampled were substantially higher than the national average in some countries."
- **Stimuli and familiarity (PDF p. 9):** "Our stimulus set presents another important set of limitations. … the level of exposure to, and thus familiarity with, any given headline in our study undoubtedly varied substantially across countries. It is possible that this variation in familiarity may have influenced our results".
- **Format and scope (PDF p. 9):** "another limitation of our stimulus set is that we presented only news headlines. … we examined only relatively clear-cut cases of true versus false statements. … we focused on misinformation about COVID-19 and examined a specific set of 45 headlines."
- **Hypothetical sharing (PDF p. 9):** "Another limitation is that our measures of sharing were hypothetical."
- **Pre-registration scope (PDF p. 3):** "in our pre-registration, the only individual difference we indicated we would explore was performance on the Cognitive Reflection Test (CRT). The other 19 individual differences we investigate were not pre-registered, and thus those analyses should be considered post hoc." Also (PDF p. 3): "we did not pre-register that we would correct for multiple comparisons in these analyses, but did so as a robustness check". The crowd AUC analysis "was not pre-registered" (PDF p. 8).
- **Tips intervention (PDF p. 8):** "Our study may in fact underestimate the effect of literacy tips, as the tips we provided were quite minimal and some were not useful in the restricted context of our survey experiment".
- **Questionnaire variation (PDF p. 10):** "The base questionnaire had 71 questions, but in some countries a few questions deemed as non-essential for this project were dropped to keep the survey within the expected time for completion".

## Data availability and exemptions

- PDF p. 10: "Data availability: Data are accessible through this link: https://osf.io/g65qu/." "Code availability: Code and materials are accessible through this link: https://osf.io/g65qu/." Analyses used "R 3.6.1, RStudio 2022.07.0+548 and Stata 15".
- No data-availability exemption or restriction is stated. The consent text (Supplement PDF p. 4) says identifying information is removed before data are shared.

## Notes for the planner (target coverage)

- Per-country estimates behind "in every country" (C1), "in all / most countries" (C2), "across countries" (C3) and the crowd-size thresholds (C4) are printed only as figures (Figs. 3, 5, 6; Supplementary Figs. S5, S11), so they have no printed-value targets.
- The printed meta-analytic Prompt and Tips estimates (C3) are reported with Fig. 5a/5d, which plot per cent change relative to the Sharing condition; the pre-registration specifies an interaction coefficient. The text does not state which scale the printed *b* uses.
- Supplementary Table S7 column 3 repeats the C1/C2 coefficients from the main text, with two-sided *p* values; these are separate targets (separate printed location).
