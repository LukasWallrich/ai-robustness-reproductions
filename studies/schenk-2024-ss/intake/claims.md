# Claims: Schenk, Müller & Keiser (2024), "Social Status and the Moral Acceptance of Artificial Intelligence", *Sociological Science* 11: 989–1016

Page convention: `page` in `targets.yaml` is the **PDF page** of `intake/paper.pdf` (PDF page = printed journal page − 988). Quotes below give both. Supplement pages are S1–S3.

## Shared design (applies to all focal claims)

- **Design:** factorial survey experiment (FSE), not preregistered. Seven vignette dimensions: situation (3), agent type (3: self-learning AI, simple computer program, human), organizational status (2: among top vs. among bottom positions in a third-party ranking), anthropomorphization & gender (3: functional serial number "G4-PLV", male name "Paul", female name "Claudia"), outcome (2), transparency (2), bias (2). The human × functional-framing combination is excluded (384-vignette universe); a D-efficient fraction of 132 vignettes is split into 22 decks of 6 vignettes. Respondents are randomly assigned to a deck; the order of situations, and of vignettes within situation, is randomized.
- **Population / sample:** Prolific crowd workers with German as first language, quota-sampled on gender and age; 578 respondents, mostly resident in Germany, Switzerland or Austria; young and well educated relative to the population.
- **Unit and repetition:** the vignette judgment; each respondent rates 6 vignettes (Table 3: 3468 judgments in the pooled model). Judgments are nested in respondents (and decks; deck level ignored because of its small ICC).
- **Outcome measure:** single item "The fact that the [organization] is using this [agent] seems to me…", 1 "extremely morally questionable" to 7 "not morally questionable at all"; higher = more morally acceptable. The construct named is moral acceptability/permissibility of employing the agent.
- **Model:** multilevel linear regression with random intercepts for respondents (two levels: vignettes, respondents). Predictors: all vignette dimensions (dummies), respondent controls (gender, age, years of schooling, PPP-adjusted household equivalence income, region) and vignette order. Missing values handled by multiple imputation (10 imputations). R 4.3.0. Unstandardized coefficients with standard errors; two-tailed tests.
- **Decision criterion (authors'):** two-tailed significance at the 5 percent level ("statistically significant at the 5 percent level"; Table 3 legend † p < 0.10, * p < 0.05, ** p < 0.01, *** p < 0.001). No multiplicity correction. Null hypotheses are judged "not corroborated"/"rejected" when the coefficient is not significant at conventional levels; no equivalence margin is stated. A power statement (p. 1001) is offered as support for interpreting nulls: sufficient power "to detect even very small effects of f² = 0.02 at the 5 percent level".

## Focal claims

### C1: Human agents are judged more morally acceptable than AI (H1)

- **Quote (abstract, PDF p. 1 / journal p. 989):** "We find that using AI is judged less morally acceptable than employing human agents."
- **Supporting quote (Discussion, PDF p. 18 / p. 1006):** "A human performing a task is clearly more morally acceptable to respondents than an AI system or a simple computer program performing the same task, irrespective of the outcome and the compliance with ethical standards. This supports our first hypothesis."
- **Plain language:** holding the described performance (outcome, transparency, bias), situation, organizational status and framing constant, people rate employing a human as more morally acceptable than employing a self-learning AI.
- **Estimand:** conditional mean difference in the 1–7 acceptability rating, human vs. self-learning AI (reference), from M1 (all vignettes, all agent types), adjusted for the other vignette dimensions, respondent controls and vignette order.
- **Population / unit:** vignette judgments by the 578 Prolific respondents; 3468 judgments.
- **Manipulation vs. construct:** agent type manipulated in the vignette text (human named "Paul/Claudia Müller" vs. "an artificial intelligence … able to learn by itself"); construct is agent type as a status characteristic. AI was deliberately not defined to respondents.
- **Direction and scale:** positive coefficient for "Agent: Human" (ref. AI) on the 7-point scale.
- **Combination:** single coefficient (M1 "Agent: Human").
- **Decision criterion:** coefficient positive and significant at p < 0.05 two-tailed (reported at p < 0.001).
- **Targets:** `t3_m1_human_b`, `t3_m1_human_se`, `t3_m1_human_p`, `txt_p14_human_b`, `t3_m1_n_vignettes`, `t3_m1_n_resp`, `abs_n_participants`, `txt_p12_n_participants`, `txt_p12_n_judgments`.

### C2: AI used in high-status organizations is judged more morally acceptable than in low-status organizations (H5)

- **Quote (abstract, PDF p. 1 / p. 989):** "AI used in high-status organizations is judged more morally acceptable than in low-status organizations."
- **Supporting quote (Results, PDF p. 14 / p. 1002):** "M2 for the AI is of special interest. … Organizational status has a positive impact on the moral acceptability of AI. If the organization employing the AI is among the top positions in a ranking, the use of AI to perform a task is rated more morally acceptable."
- **Supporting quote (Discussion, PDF p. 18 / p. 1006):** "If an AI is employed in an organization with a top position in a ranking, its use is deemed more morally permissible compared to an AI in an organization with a low ranking. This finding supports our fifth hypothesis".
- **Plain language:** among vignettes describing an AI, the same AI use is rated more morally acceptable when the employing organization is near the top of a third-party ranking than near the bottom.
- **Estimand:** conditional mean difference in the 1–7 rating, top vs. bottom ranking position, within AI vignettes only (M2), adjusted for the other vignette dimensions, respondent controls and vignette order.
- **Population / unit:** AI-vignette judgments (1262) from 578 respondents.
- **Manipulation vs. construct:** organizational status manipulated as "occupies one of the first places" vs. "one of the last places on a ranking of all German [hospitals/recruitment agencies/daily newspapers]"; construct is organizational status. No manipulation check is reported.
- **Direction and scale:** positive coefficient for "Organizational status" (top = 1) on the 7-point scale.
- **Combination:** single coefficient (M2 "Organizational status"). The authors also show the pooled effect (M1) and similar effects for CP and human (M3, M4), listed as secondary claims.
- **Decision criterion:** positive and significant at p < 0.05 two-tailed (reported at p < 0.05).
- **Targets:** `t3_m2_orgstatus_b`, `t3_m2_orgstatus_se`, `t3_m2_orgstatus_p`, `txt_p17_m2_orgstatus_b`, `t3_m2_n_vignettes`, `t3_m2_n_resp`.

### C3: AI and simple computer programs do not differ in moral acceptability (H2 not corroborated)

- **Quote (abstract, PDF p. 1 / p. 989):** "No differences were found between computer programs and AI."
- **Supporting quote (Discussion, PDF p. 19 / p. 1007):** "A self-learning AI is not evaluated differently than a simple computer program. … self-learning AI does not have a lower (or higher) status value than simple computer programs when it comes to moral acceptability. Thus, H2 is not corroborated."
- **Plain language:** after holding other vignette features constant, employing a simple computer program is rated about the same as employing a self-learning AI.
- **Estimand:** conditional mean difference in the 1–7 rating, simple computer program vs. AI (reference), M1.
- **Population / unit:** as C1 (3468 judgments, 578 respondents).
- **Manipulation vs. construct:** agent described as a "simple computer program" vs. a self-learning "artificial intelligence"; construct is agent type (AI vs. CP as distinct status categories).
- **Direction and scale:** H2 predicted CP > AI (positive coefficient); the claim made is the absence of a difference on the 7-point scale.
- **Combination:** single coefficient (M1 "Agent: Simple computer program").
- **Decision criterion:** not significant at p < 0.05 two-tailed (no star printed, i.e. p ≥ 0.10 by the table legend). No equivalence bound is stated.
- **Targets:** `t3_m1_cp_b`, `t3_m1_cp_se` (plus the shared M1 sample sizes listed under C1).

### C4: Neither anthropomorphic nor gender framing affects moral acceptability of AI (H3 and H4 not confirmed)

- **Quote (abstract, PDF p. 1 / p. 989):** "Neither anthropomorphic nor gender framing had an effect."
- **Supporting quotes (Discussion, PDF pp. 19–20 / pp. 1007–1008):** "Likewise, we cannot confirm our third hypothesis on anthropomorphic framing. Although functional framing leads to a slight decrease in moral acceptability in contrast to female framing, the effect does not reach any conventional level of statistical significance." and "An agent's gender does not have an impact on moral acceptability either. Consequently, we must also reject H4."
- **Supporting quote (Results, PDF p. 14 / p. 1002):** "As before, we do not find significant effects of male gender framing or a functional framing by a serial number in contrast to female gender framing. A post-hoc test on the equality of the coefficients for male gender framing and functional framing turns out insignificant (F = 0.4674, p > 0.1)."
- **Plain language:** whether the AI is given a serial number, a male name or a female name makes no detectable difference to how morally acceptable its use is judged; the same holds in the pooled model across agents.
- **Estimand:** conditional mean differences in the 1–7 rating for male-name framing vs. female-name framing (H4) and functional serial-number framing vs. female-name framing (H3, anthropomorphization), in M2 (AI only; H3/H4 are stated for AI) and in M1 (pooled); plus the Wald/F test of equal male and functional coefficients (reported in the M2 paragraph; the model is not stated explicitly).
- **Population / unit:** M2: 1262 AI-vignette judgments; M1: 3468 judgments; 578 respondents.
- **Manipulation vs. construct:** names "Paul" (male) / "Claudia" (female) vs. serial number "G4-PLV"; constructs are anthropomorphization and gender as status characteristics. The anthropomorphism contrast in the table is functional vs. *female* name (reference), not vs. any human name.
- **Direction and scale:** H3 predicted anthropomorphic framing raises acceptability (functional coefficient negative); H4 is undirected. The claim made is no effect for either.
- **Combination:** all framing contrasts non-significant (all of: M2 male, M2 functional, the male-vs-functional F test; M1 male and functional reported as also non-significant).
- **Decision criterion:** each contrast not significant at p < 0.05 two-tailed; no equivalence bound.
- **Targets:** `t3_m2_male_b`, `t3_m2_male_se`, `t3_m2_functional_b`, `t3_m2_functional_se`, `txt_p14_framing_eq_f`, `txt_p14_framing_eq_p`, `t3_m1_male_b`, `t3_m1_male_se`, `t3_m1_functional_b`, `t3_m1_functional_se`, plus M2/M1 sample sizes above.

## Secondary claims (no targets required)

- **SC1, human vs. computer program (PDF p. 14 / p. 1002):** "A post-hoc test on the equality of the coefficients for the simple computer program and the human agent yields a highly significant result (F = 326.67, p < 0.001). Hence, respondents also evaluate the computer program differently from the human agent." Also in the Conclusion (PDF p. 21 / p. 1009): "human agents are judged as more morally acceptable than AI and simple computer programs".
- **SC2, pooled organizational-status effect (PDF p. 14 / p. 1002):** "We find a highly significant positive effect of organizational status on moral acceptability." (M1, all agents.)
- **SC3, status effect consistent across agent types (PDF p. 17 / p. 1005; p. 1009):** "We find that neither the interaction term with the simple computer program nor that with the human agent is statistically significant at the 5 percent level (Table 3). … A lower AIC of 13,131 for M1 indicates a better fit compared to an AIC of 13,136 for M5." Conclusion: "the effect of organizational ranking is highly consistent across human agents, AI, and simple computer programs."
- **SC4, agent type rivals performance (PDF p. 14 / p. 1002; p. 1006):** "the human agent effect is slightly stronger in absolute magnitude (b = 1.17) than the outcome (b = −1.10) and bias effects (b = −1.05) and more than twice as larger than the transparency effect (b = 0.53)." Discussion: "To respondents, it is more important who does the task than how they do the task."
- **SC5, performance outweighs organizational status for AI (PDF p. 17 / p. 1005):** "The absolute magnitude of these effects (b = −1.12, b = −0.77, b = 0.52, respectively) are substantially stronger than the effect of the organizational ranking (b = 0.20)."
- **SC6, combined status vs. performance (PDF p. 20 / p. 1008):** "the moral acceptability of a human agent in an organization with a top ranking is estimated to be around 1.5 scale points higher on average than an AI in an organization with a bottom ranking. … An agent producing a positive outcome in a fair and transparent way is rated around 2.6 scale points higher on average than an agent producing a negative outcome in a biased and opaque way." The abstract's closing sentence ("human agents in high-status organizations receive a moral surplus purely based on their structural position") rests on C1 plus SC2.
- **SC7, situation effects (PDF p. 17 / p. 1005):** AI and CP are judged less acceptable in medical diagnosis than in newspaper fact-checking (M2, M3); the reverse holds for the human agent (M4).

## Stated limitations and caveats (quoted)

- PDF p. 21 / p. 1009: "We want to point out two limitations of our study. First, we administered the survey online with a non-representative sample of German-speaking respondents on Prolific. … Still, future research should try to replicate our results with more representative samples of the general population. Second, we had to make a selection of situations for the vignettes. We chose three situations of special interest to sociological and ethical debates. Future studies should include additional situations."
- PDF p. 12 / p. 1000: "The experiment was not preregistered." and "Although the topic of the survey was deliberately chosen to be broader than AI, we can't rule out a certain amount of self-selection of participants especially interested in new technologies."
- PDF p. 13 / p. 1001: "Only the model for the human agent is very slightly underpowered with β = 0.77".
- PDF p. 20 / p. 1008: "Of course, these calculations need to be taken with a grain of salt, not to suggest a false sense of precision of statistical effect sizes."

## Data availability

- PDF p. 1 / p. 989: "Reproducibility Package: A reproduction package with data, codebook, and statistical code is available through the following link: https://doi.org/10.5281/zenodo.13850548". No data-availability exemption or restricted component is stated.

## Extraction notes for later steps

- **Sample-size inconsistency:** the Methods text says "we arrive at 3,648 vignette judgments" (PDF p. 12 / p. 1000), while Table 3 prints 3468 for M1 (and 578 × 6 = 3468; M2–M4 sum to 3468). Both are kept as separate targets.
- **Model label inconsistency:** the text calls the interaction model "M5" (PDF p. 17 / p. 1005), but the Table 3 column is headed "M6: All"; the supplement's Table A1 is also labelled "M6: Human" (footnote 2 refers to "M6 in Table A1").
- **Rounding:** M1 "Negative outcome" is printed as −1.1 in Table 3 but as −1.10 in the text (SC4; not a focal target).
- **p-values from stars:** Table 3 prints significance as stars only. Targets of kind `p` for table coefficients transcribe the band implied by the printed star via the table legend (e.g., three stars → "< 0.001"). No `p` target is created for unstarred (null) coefficients.
