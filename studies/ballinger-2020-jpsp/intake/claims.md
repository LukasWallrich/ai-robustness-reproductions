# Focal claims: Ballinger & Crocker (2020), JPSP

**Paper:** "Understanding Whites' Perceptions of Multicultural Policies: A (Non)Zero-Sum Framework?" (accepted manuscript, `intake/paper.pdf`; online tables in `intake/supplement.pdf`).

**Page convention.** Pages are PDF pages of `intake/paper.pdf`. The manuscript's printed page number is one less (PDF p. 16 = printed p. 15). Supplement pages (marked "Supp.") are PDF pages of `intake/supplement.pdf`, which equal its printed page numbers.

**Overview.** The paper contrasts two hypotheses:
- **Exclusion hypothesis:** a multicultural policy that values group differences threatens Whites because they see it as excluding their group.
- **Nonzero-sum hypothesis:** Whites see such policies as valuing minorities without costing their own group, so threat does not differ from a colorblind policy.

The evidence comes from:
- one secondary analysis of public GSS data (Study 1);
- five reported experiments (Studies 2–6);
- an internal Bayesian meta-analysis of seven experiments (N = 1,998). The meta-analysis adds Study 6p (pilot) and Study 7, which are reported only in the supplement.

The headline claims come from the abstract (p. 4) and are restated in the General Discussion (pp. 84–85). Five focal claims are listed because the abstract states five distinct findings. The moderation finding (C5) is an explicit abstract sentence, so it is not demoted to a secondary claim.

## Authors' decision criteria (apply to C2–C5 unless noted)

- **Parameter estimation:** Bayesian brms models (4 chains, 10,000 iterations, 5,000 burn-in). Dependent measures are standardised (meta-analysis: standardised within study). Condition is coded −0.5/+0.5. Priors are N(0, 1) on the effect and intercept, Student-t(3, 0, 10) on sigma, and lkj(1) on residual correlations (pp. 27–28).
- **Credibility rule:** an effect is "credible" when the 95% HDI excludes zero. The authors write: "To determine whether the exclusion hypothesis was credible, we examined whether the 95% HDI included zero" (p. 29). They then write: "a null effect of diversity policy was among the 95% most credible values (see Table 1). This allowed us to reject the exclusion hypothesis as a credible explanation for the data" (p. 30). An HDI that includes zero is therefore treated as rejecting the exclusion hypothesis.
- **Hypothesis test:** BF01 (null over alternative model) from the Savage–Dickey density ratio (p. 30). Labels follow "Jeffreys's (1961) guidelines" (p. 30); no numeric cutoffs are printed. The labels used in the paper are:
  - "decisive" (BF01 = 671.91, 1,449.85);
  - "strong" (23.36, 79.27, 632.34);
  - "moderately favored" (5.00);
  - "slightly more credible" for the alternative (0.86);
  - "inconclusive" (1.05, 1.03);
  - for the Study 6 alternative, BF01 = .01 is read as "100 times more consistent" with the alternative (p. 73).
- **Identity threat:** a multivariate model with four indicators: bias expectations, belonging (reverse-scored), negative affect and performance expectations (reverse-scored). **The overall threat claim rests on the multivariate BF01, not on the per-indicator HDIs.** In Study 4 and the meta-analysis, the HDIs for bias expectations and belonging exclude zero in the threat direction, yet the authors conclude "no increase" because BF01 > 1 favours the null model.
- **ROPEs** (e.g., [−.145, .145] in Study 2; [−.179, .179] in the meta-analysis) are used only for design sensitivity ("statistical validity", p. 20, p. 75). They are not used as a decision rule for the results.
- **Frequentist parts:**
  - Study 1 uses "significant" without a stated alpha. The usage implies α = .05: p = .068 is called non-significant (p. 16).
  - Manipulation checks use Welch ANOVAs and Tukey-HSD pairwise tests, with "p < .05 using Tukey's HSD corrections" (figure notes, pp. 57, 70).

---

## C1: Whites' support for affirmative action rose, and zero-sum views fell, 2008–2018 (Study 1)

- **Quote (p. 4, abstract):** "Reanalyzing nationally representative data, Study 1 showed that over the past 10 years, White Americans have become more supportive of diversity policies that explicitly recognize group memberships and have become less likely to view these policies as harmful to their group."
- **Quote (p. 84, General Discussion):** "Using nationally representative data, Study 1 found that, over the past 10 years, White Americans have become more supportive of affirmative action policies that explicitly recognize group memberships. Likewise, they have become less likely to view such policies as harmful to their group. These findings remained statistically significant after controlling for respondent demographics".
- **Plain language:** From 2008 to 2018, White GSS respondents became more favourable to preferential hiring of Black people. They also became less likely to think a White person would lose a job to a less-qualified Black person.
- **Estimand:** the linear yearly change (in SD units of the standardised outcome) in (a) AFFRMACT support and (b) DISCAFF perceived harm to Whites. The authors also report a quadratic term and models controlling for sex, age, education and party ID.
- **Population:** non-Hispanic White U.S. adult household residents. **Data:** General Social Survey, 2008–2018 biennial waves. The paper gives N = 10,269 respondents, with year ns on p. 14. Item-level ns are smaller: AFFRMACT and DISCAFF are asked of subsamples, and "No answer"/"Don't know" responses are dropped (p. 15, fn. 3).
- **Design:** repeated cross-sections, analysed with OLS linear regression. Year is coded 0 = 2008 in one-year units, and all variables except year and sex are standardised (p. 16). Survey weights are not mentioned. **Unit:** respondent. **Repetition:** six waves; one dataset.
- **Measures against construct:**
  - "Support for diversity policies that explicitly recognize group memberships" is measured by one item: support for preferential hiring and promotion of Black people (4-point scale).
  - "Viewing these policies as harmful to their group" is measured by one item: the likelihood that a White person loses a job or promotion to an equally or less qualified Black person (3-point scale). The authors interpret this as zero-sum thinking.
  - The abstract generalises from affirmative action to "diversity policies"; the measures concern only affirmative action for Black people.
- **Direction and scale:** (a) positive year coefficient; (b) negative year coefficient; both in SD units per year.
- **Combination:** **all.** Both trends must hold. The discussion adds that both "remained statistically significant after controlling for respondent demographics". For support, the printed controlled test is the quadratic term; for harm, it is the linear term.
- **Decision criterion:** p < .05 (implied); 95% CIs are reported.
- **Targets:** `s1_*`.

## C2: A multicultural (vs. colorblind) policy does not increase Whites' anticipated social identity threat (Studies 2–6, meta-analysis)

- **Quote (p. 4, abstract):** "Five experiments further showed that a multicultural (vs. colorblind) policy did not increase Whites' experiences of social identity threat (Studies 2-6)". Also: "An internal meta-analysis (N = 1,998) supported these conclusions".
- **Quote (p. 84):** "Relative to a colorblind policy, a multicultural policy did not increase indications of identity threat among Whites (Studies 2-6)."
- **Plain language:** Reading a company mission statement that celebrates group differences, rather than one that stresses sameness, does not make White participants expect more bias, less belonging, more negative affect or lower performance at that company.
- **Estimand:** the standardised mean difference, multicultural − colorblind, on each of four threat indicators, estimated jointly in a multivariate model. The test compares the null model with the alternative model with BF01.
- **Population:**
  - non-Hispanic White U.S. undergraduates at Ohio State (Study 2, N = 199; Study 5, N = 327 analysed);
  - non-Hispanic White U.S. MTurk adults (Study 3, N = 221; Study 4, N = 393; Study 6, N = 277 analysed).
- **Design:** between-participants random assignment to a fictitious company (CCG) mission statement:
  - Studies 2–3: 2 (policy) × 2 (coworker race);
  - Study 4: 2 × 2 (status-threat information);
  - Studies 5–6: four conditions, with the colorblind vs. multicultural contrast fitted on that pair.
- **Unit:** participant.
- **Repetition:** five studies, plus a meta-analysis of seven studies with participants nested in study (random intercept).
- **Study 6 source:** the Study 6 colorblind vs. multicultural comparison is reported only in the supplement (Table S36, Supp. p. 41).
- **Manipulation and measures against construct:**
  - **Manipulation:** multiculturalism is "valuing group differences" (celebrating diversity and valuing ethnic background in employment decisions). The colorblind condition stresses that "we are all the same". The manipulation check (perceived valuing of group differences) succeeds in every study.
  - **Measures:** "Social identity threat" is measured by four self-report indicators of anticipated experience at the company:
    - bias expectations;
    - belonging;
    - negative affect about working with a coworker;
    - group performance expectations.
  - **Belonging item change:** in Studies 2–3, belonging is two items about feeling "included in CCG's definition of diversity" (p. 23), which overlaps with the exclusion construct of C3. Study 4 uses four Cheryan et al. items, and Study 5 uses two (p. 43, p. 55).
- **Direction and scale:** a positive βest means more threat under the multicultural policy (belonging and performance are reverse-scored). The values are standardised SD units. The claim is a null claim: no increase.
- **Combination:** **all** studies (2, 3, 4, 5, 6) plus the meta-analysis. In each, the multivariate BF01 favours the null over the alternative model. Per-indicator HDIs are reported but do not decide the claim: in Study 4 and the meta-analysis, two of the four exclude zero in the threat direction.
- **Decision criterion:** BF01 > 1 favouring the null, labelled with Jeffreys categories. The authors also use the per-indicator 95% HDI including zero (see above).
- **Targets:** `t1_*`, `t2_*`, `t3_{bias,belong,negaff,perf}_*`, `t3_threat_bf01`, `t5_{bias,belong,negaff,perf}_*`, `t5_threat_bf01`, `ts36_*`, `t9_{bias,belong,negaff,perf}_*`, `t9_threat_bf01`, `s2_n` … `s5_n`, `s*_threat_bf01_text`, `meta_*`.

## C3: A multicultural policy does not make Whites feel excluded or devalued, though it raises the perceived value of minorities' differences (nonzero-sum pattern; Studies 4–6, meta-analysis)

- **Quote (p. 4, abstract):** "...or their perceived exclusion from a company's diversity efforts (Studies 4-6). While a multicultural policy increased how much Whites believed an organization generally valued diversity and specifically valued the group differences of racial minorities, it did not decrease how much Whites believed their own group differences were valued (Studies 4-5)."
- **Quote (p. 85):** "Across all our reported studies and additional data reported in the supplemental materials, the multicultural (vs. colorblind) policy increased how much Whites believed an organization generally valued diversity and specifically valued the group differences of racial and ethnic minorities. However, it did not decrease how much Whites believed their own group differences were valued."
- **Plain language:** Compared with the colorblind policy, the multicultural policy makes White participants think the company values group differences and minorities' differences more. It does not make them think Whites are less included in the company's definition of diversity or that Whites' own differences are valued less.
- **Estimand:** standardised mean differences, multicultural − colorblind, on:
  - (a) "Whites included in CCG's definition of diversity" (1 item, 1–7);
  - (b) how much the company values Whites (1 item, 1–7);
  - (c) how much it values Blacks, Asians and Hispanics (3-item composite);
  - (d) perceived valuing of group differences (manipulation check, 1 item, 1–7).
- **Population and design:** as in C2.
  - Study 4 (N = 393, MTurk) and Study 5 (N = 327, undergraduates) give (a)–(c) as Bayesian univariate models.
  - Study 6 gives (a) only as a Tukey pairwise test among four conditions.
  - The meta-analysis pools Studies 4–7 and 6p (N = 802–960 depending on measure).
- **Unit:** participant.
- **Measures against construct:**
  - "Perceived exclusion" is a single-item rating of Whites' inclusion in the company's definition of diversity.
  - "Own group differences valued" is a single-item rating of how much the company values Whites.
  - "Generally valued diversity" is the manipulation-check item.
- **Direction and scale:** the expected pattern is (a) ≈ 0, (b) ≈ 0, (c) > 0 and (d) > 0, in standardised units; manipulation checks are in raw 1–7 means.
- **Combination:** a **pattern**, which requires all of:
  - no increase in exclusion (Studies 4, 5, 6 and the meta-analysis);
  - no decrease in Whites' differences valued (Studies 4, 5 and the meta-analysis);
  - an increase in perceived valuing of group differences (Studies 4, 5 and the meta-analysis);
  - an increase in minorities' differences valued (Study 4 and the meta-analysis).
- **Study 5 minorities' differences:** in Study 5 alone, this HDI includes zero and BF01 = 1.72; the abstract's "Studies 4-5" wording glosses over this.
- **Decision criterion:**
  - **Null parts:** HDI including zero and BF01 > 1 (e.g., "moderately favored", BF01 = 5.00, p. 49).
  - **Positive parts:** HDI excluding zero, with BF01 < 1 in the meta-analysis.
  - **Manipulation checks:** p < .05 (Welch or Tukey).
  - **Study 6 exclusion:** non-significant Tukey t test.
- **Targets:** `t3_{incl,wval,mval}*`, `t5_{incl,wval,mval}*`, `t9_{incl,wval,mval,gdval}*`, `s4_gdval_*`, `s5_gdval_*`, `s6_incl_cm_*`, `s4_incl_bf01_text`, `meta_incl_bf01_text`.

## C4: A multicultural policy that narrowly excludes Whites does increase their identity threat (Study 6)

- **Quote (p. 4, abstract):** "A multicultural policy only threatened Whites when group differences were narrowly defined to exclude their group (Study 6)."
- **Quote (p. 73):** "Critically, the hypothesis test indicated a strong preference for the alternative model, which stated that group-based exclusion increased Whites' identity threat, BF01 = .01."
- **Plain language:** When the policy says that only non-White minorities' differences are valuable, White participants feel their group is less included. They also show more identity threat than under the standard multicultural policy.
- **Estimand:** the standardised mean difference, exclusive multicultural − multicultural, on the four threat indicators (multivariate; BF01 null vs. alternative). The manipulation check is the difference in the "Whites included" item.
- **Population and design:** non-Hispanic White MTurk adults; N = 277 after exclusions across four conditions. The analysed comparison uses only the multicultural and exclusive conditions (n = 160 reported for the design analysis, p. 67).
- **Unit:** participant. **Repetition:** one study. The pilot Study 6p is in the supplement only.
- **Manipulation against construct:** the exclusive condition values "only the differences of non-White racial minorities" (p. 67). The manipulation check shows lower perceived inclusion of Whites. The construct named is "group-based exclusion".
- **Direction:** a positive βest means more threat in the exclusive condition. The claim expects BF01 < 1 (favouring the alternative) and threat increased.
- **Combination:** a multivariate test. The authors report "higher bias expectations and lower belonging"; negative affect and performance HDIs include zero. The claim rests on the multivariate BF01, with the inclusion manipulation check as a precondition.
- **Decision criterion:** BF01 well below 1 ("strong preference for the alternative"); the manipulation check uses Tukey p < .05.
- **Targets:** `t8_*`, `s6_threat_bf01_text`, `s6_incl_exc_*`, `s6_incl_mc_*`, `s6_n`, `s6_n_mc_exc`.

## C5: The non-effect of multicultural policy on threat is not moderated by need to belong, ethnic identification, political ideology or coworker race (meta-analysis)

- **Quote (p. 4, abstract):** "An internal meta-analysis (N = 1,998) supported these conclusions and found they did not depend on need to belong, ethnic identification, political ideology, or the imagined presence of an outgroup coworker."
- **Quote (p. 81):** "For each moderator, the hypothesis tests strongly supported the main effects models over the interaction models. Thus, the perceived threat of multiculturalism was not moderated by individual differences or situational factors."
- **Plain language:** The colorblind-vs-multicultural effect on threat is the same for participants high or low in ethnic identification, need to belong or conservatism, and for those imagining a Black or White coworker.
- **Estimand:** the policy × moderator interaction coefficients on the four threat indicators in multilevel multivariate models (participants nested in study). The test compares the main-effects model with the interaction model using BF01.
- **Population:** meta-analytic samples; N per moderator is 457–1,415.
  - Coworker race was manipulated only in Studies 2–3. Its meta-analytic N = 457 equals Study 2 (199) plus Study 3 before exclusions (258), so the meta-analysis may include Study 3 participants excluded from the Study 3 report. The paper does not state this.
  - Need to belong is not listed among the Study 3 measures (pp. 34–35).
  - Political ideology is a 7-point conservatism score.
- **Direction:** a null claim. BF01 > 1 means support for the main-effects model.
- **Combination:** **all** four moderators. Each BF01 must favour the main-effects model. For political ideology, the bias-expectations interaction HDI excludes zero (βest = .12), but the authors rely on BF01.
- **Decision criterion:** BF01 ("strongly supported"), Jeffreys labels.
- **Targets:** `t10_*`.

---

## Secondary claims (no targets required)

- **SC1: All-inclusive multiculturalism (AIM).** Explicitly including Whites raises perceived inclusion (meta-analysis) but does not lower identity threat (Study 5, meta-analysis).
  - Quote (p. 80): "Importantly, hypothesis testing revealed a strong preference for the null hypothesis that Whites' experiences of identity threat did not differ between the multicultural and AIM policies, BF01 = 22.06."
  - In Study 5 alone, AIM did not credibly raise inclusion. Quote (p. 62): "Hypothesis testing further supported the idea that explicitly including Whites in an AIM policy did not increase perceptions of inclusion, BF01 = 2.55". Study 6 found it did (p. 71).
- **SC2: Correlational nonzero-sum evidence.** Perceived valuing of minorities correlates positively with perceived valuing of Whites.
  - Quote (p. 79): "the more participants believed the company valued racial minorities, the more they believed the company also valued Whites, r = .63, Z' = 12.21, p < .001". Study 4: r = .70 (p. 51); Study 5: r = .68 (p. 64).
  - Perceived valuing of group differences correlates with less threat in the meta-analysis (p. 78).
- **SC3: Status-threat information does not mask the policy effect (Study 4).** Quote (p. 48): "The hypothesis test revealed a strong preference for the main effects model over the interaction model, BF01 = 632.34."
- **SC4: Study 1 trends are not moderated by sex, age, education or party ID** (pp. 16, 18). Quote (p. 89): "the findings in Study 1 were not moderated by respondent age, which suggest a broader cultural shift in views of multicultural policies".
- **SC5: Perceived exclusion is associated with threat.** Quote (p. 86): "A meta-analysis of all our data showed that perceptions that Whites were excluded from a company's diversity policy correlated positively with indicators of identity threat."
- **SC6: Exploratory downstream effects.** The multicultural policy lowered compassionate goals in Study 2 (BF01 = 0.78, p. 30) and in the meta-analysis (Table 9, BF01 = 0.29). In Study 4 it also lowered career opportunities (BF01 = 0.86, p. 46). Quote (p. 46): "these results provided some evidence that the multicultural policy increased downstream consequences of identity threat among Whites."

## Stated limitations (verbatim)

- p. 78: "Relative to the colorblind condition, the multicultural condition increased Whites' expectations of encountering bias and reduced their feelings of belonging. However, the effect sizes were relatively small which warrants caution regarding their practical significance."
- p. 88: "These conclusions were drawn from samples of university undergraduates and American adults recruited through online crowdsourcing platforms. ... they may limit the generalizability of the reported findings. Specifically, university undergraduates and online samples tend to be more educated and liberal than the general population ... and are generally more supportive of diversity efforts."
- p. 88: "The present samples also drew from younger populations."
- p. 89: "Our research also used a similar operationalization of multiculturalism across all our experiments. ... future research could take a different approach, examining whether other manifestations of multiculturalism (e.g., affirmative action policies, diversity trainings, etc.) elicit similar effects."
- p. 89: "This research examined how non-Hispanic White Americans responded to multicultural and colorblind policies. Future research should also examine how diversity policies affect the experiences of racial and ethnic minorities."
- p. 91: "These findings should not be interpreted to imply that multiculturalism no longer poses a threat in every situation or for every person."
- p. 65: alternative explanations the authors raised for Studies 2–5. They then addressed these with Study 6: "Whites' experiences of social identity threat may be too subtle for our self-report measures to detect."
- p. 75, fn. 18: "To our knowledge, no current statistical methods allow us to calculate a maximum ROPE width while accounting for the random effect of study."

## Data availability and exemptions

- p. 3: "Open Research Practices: All study materials, data files, analysis scripts and output, and supplementary materials are available via OSF: https://osf.io/z4umr/?view_only=ba614bdcf2664a3cbcd52f129590e639". The paper states **no data-availability exemption**.
- Study 1 uses the public General Social Survey (p. 14).
- Studies 6p and 7 enter the meta-analysis but are reported only in the supplement (p. 40 fn. 11; p. 67 fn. 16).

## Notes for planners

- **Exclusions.** Studies 3, 5 and 6 exclude participants who failed any data-quality check (n = 37, 30 and 47 respectively). The supplement reports all-participant analyses, which the authors say "do not significantly change the interpretation" (pp. 36, 56, 68).
- **Coding of "Whites included".** In Study 6, the test for Whites' inclusion is reported as "more excluded from the multicultural versus colorblind policy, t(273) = 1.18". The sign convention of this t is not stated.
- **Table 9 typesetting.** The HDI for "Whites' differences valued" is printed without a comma ("[-.21 .17]"). The BF01 for the manipulation checks is printed as "0.01 x 10-5" (transcribed as `0.01e-5`).
- **Values excluded from targets.** Bayes R² columns are not included as targets. They are reported as effect sizes, but no focal claim's decision rests on them.
