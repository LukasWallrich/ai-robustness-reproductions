# Tier 2 tickets

## T2-01 · Age coding in the adjusted GSS trends (concordance)

The paper and script rerun agree on the adjusted regressions, while the independent recode gives different estimates and confidence intervals. The released script excludes the open-ended oldest age category. The recode assigns its lower endpoint to every member of that category. Refit the recode twice with only this treatment changed. Compare both focal adjusted terms, sample sizes, standard errors, p values and 95% confidence intervals with both saved pipelines. Agreement can identify the source of the computation difference. The comparison cannot recover respondents' exact ages or establish how the population trend would change with survey weights.

## T2-02 · Method labels in paper-to-rerun Bayes-factor concordance

The comparison engine reports inconsistent estimation methods for paper targets labelled `bayes_factor` and reruns labelled `bridge_sampling`. The original scripts call brms Bayes factors. Run the original comparator in memory on the same rows with the method labels harmonised, preserving values, Monte Carlo errors and diagnostics. Tabulate the original and diagnostic comparisons. This tests the effect of metadata on concordance and cannot validate the historical draws or override the official results.

## Post-lock candidate dispositions

- **PX-01.** The extract lacks weights, strata and sampling units. T1-06 reports wave-specific valid counts and models variation across waves. A design-based comparison needs the missing design information. The gap between ballot assignment and a valid response limits interpretation.
- **PX-02.** The two GSS items measure support for preferential hiring and perceived harm. The historical link to multicultural mission statements requires other measurements.
- **PX-03.** Repeated cross-sections cannot identify period and cohort mechanisms separately. No released measure identifies historical policy exposure.
- **PX-04.** The randomized messages vary valuation and employment rules together. Their independent effects require a different experiment.
- **PX-05.** Absolute rating pairs and their correlations leave shared company impressions and perceived tradeoffs unidentified.
- **PX-06.** Study 6 randomizes the complete statement. Its employment and inclusion cues co-vary, leaving the proposed mediator unidentified.

The prior-knowledge inventory provides conceptual qualifications, subsequent studies using different measurements and a related thesis with uncertain sample overlap. None identifies an additional diagnostic for these records. Study 4 scaling and sample order are already covered by T1-01 and T1-07. Small degrees-of-freedom and effect-size differences without an identified source stay unresolved.
