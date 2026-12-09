# External candidates

Ideas from a paper-only reviewer that saw no data, code, memo or earlier result. They are unproven hypotheses with no vote and no protection. Severity is the reviewer's opinion.

The review is partial: some stages did not finish, so a missing topic is not a clean one.

## X-01 (major)

- **Blinding status:** outcome-blind
- **Concern:** The historical validation regressions have more observations than the stated target-adjacent group, leaving the wartime damage comparison and its connection to the main exposure measure unresolved.
- **Reasoning:** Table 4 describes outcomes in target-adjacent municipalities, of which the baseline design names 1,384. Column (1) has 2,342 damage observations, 2,423 building-age observations and 2,245 tax-growth observations, exceeding that group by 958, 1,039 and 861 respectively. Those counts fit within the full 2,442-municipality sample if some outcomes are unavailable. Another possibility is that municipalities contribute several municipality–target observations. Including comparison municipalities with zero tonnage would combine a between-group difference with the dose relationship among neighbours of actual targets. Repeated neighbours would change weighting and could share the same target-level exposure across rows. The assignment rules matter for the main comparison too, since the manuscript does not say how it handled neighbours of several centres, eligibility for both groups, or adjacency to an unmatched official target.
- **Counterargument:** The column counts are consistent with a full-sample, one-row-per-municipality design, which could be appropriate for validating the overall proxy. Table 4 also reports province-clustered estimates. The counts and clustering alone cannot reveal the estimand or show that assignment and weighting are correct.
- **Suggested remedy:** Give a compact flow from official targets through matching and adjacency to each Table 4 sample. State how overlap and multiple neighbours were handled, what tonnage comparison municipalities received, and which records were unavailable. If the stated purpose is to establish a dose relationship among actual target neighbours, report that relationship on that group.
- **Source (manuscript, p. 15):** “Our preferred speciﬁcation compares all 1,384 municipalities adjacent to the 314 locations”
- **Source (manuscript, p. 20):** “In all panels, the dependent variable measured in target-adjacent municipalities is regressed on the IHST of post-armistice Allied bombings that hit the adjacent targeted location”
- **Source (manuscript, p. 15):** “to all 1,058 municipalities adjacent to the 314 locations matched to target municipalities”
- **Source (manuscript, p. 20):** “In all panels, the dependent variable measured in target-adjacent municipalities is regressed on the IHST of”
- **Source (manuscript, p. 20):** “Table 4. Consequences of Allied Bombings in Target-Adjacent Municipalities.”

## X-02 (major)

- **Blinding status:** outcome-blind
- **Concern:** The stated wartime dose contrast overstates how much the historical exposure proxy predicts tax growth.
- **Reasoning:** The paper reports €12.6 or 9.5% more tax growth for a roughly threefold increase in tonnage. Using the reported 39 and 114 tons and the standard inverse hyperbolic sine of tonnage, code gives asinh(114) − asinh(39) = 1.07249. In Table 4 panel C column (5), that gives €4.50, or 3.40% of the reported mean. Multiplying its slope by 3 gives €12.594 and 9.52%, reproducing the prose. Even the largest printed slope, in column (1), gives €4.91 for the stated percentile contrast. The positive relationship survives, but this dose response offers weaker quantitative validation than the text claims.
- **Counterargument:** A differently scaled transformation or a contrast defined directly on the transformed scale could change the calculation. The manuscript describes the contrast as threefold growth in raw tonnage and the table labels the regressor as its IHST. The separate binary adjacency comparison can still show a larger fiscal contrast.
- **Suggested remedy:** State the transformation and raw-tonnage contrast explicitly and recompute the historical dose magnitudes consistently across the three panels.
- **Source (manuscript, p. 18):** “increased the change in per-capita revenues from local taxes after 1993 in adjacent municipalities by €12.6 or 9.5% from the mean”
- **Source (manuscript, p. 20):** “the 25th percentile of the tons of bombings is equal to 39 tons, while the median is equal to 114 tons.”
- **Source (manuscript, p. 18):** “Speciﬁcally, a three-fold increase in the tons of explosives dropped on a”
- **Source (manuscript, p. 18):** “change in per-capita revenues from local taxes after 1993 in adjacent municipalities by €12.6 or”
- **Source (manuscript, p. 20):** “bombings is equal to 39 tons, while the median is equal to 114 tons.”
- **Source (manuscript, p. 10):** “on the inverse hyperbolic sine transformation (IHST) of the tons of Allied bombings”

## X-03 (major)

- **Blinding status:** outcome-blind
- **Concern:** The statutory transfer rule does not establish a budget-neutral swap for all realised 1993 property-tax receipts.
- **Reasoning:** Article 35 calculates the ordinary-fund offset using a 4-per-thousand rate and adjusts for receipts lost from abolishing the previous property-appreciation tax. The manuscript allows municipalities to set rates up to 7 per thousand in the first permanent year. Accordingly, mechanically available municipal resources can vary through the above-minimum portion and the replacement of the previous tax. This matters for attributing subsequent spending changes exclusively to the revenue mix and for treating changes in municipal budget size as entirely discretionary responses.
- **Counterargument:** The statutory rule comes close to an offset for the floor-rate component, especially if previous receipts were stable and correctly compensated. Chosen rates above the minimum are themselves policy responses. The direction and size of the resulting net resource difference between exposure groups remain empirical questions.
- **Suggested remedy:** Describe the statutory offset accurately and show the early contrast in total available resources alongside tax and transfer receipts. If the budget-neutral comparison cannot be established, interpret spending results as responses to the implemented reform package.
- **Source (manuscript, p. 4):** “Starting in 1993, the LPT became permanent. At this time, local governments could set their preferred tax rate between 0.4% and 0.7%.”
- **Source (manuscript, p. 4):** “governments could set their preferred tax rate between 0.4% and 0.7%.”
- **Source (manuscript, p. 6):** “the reform did not mechanically change the overall size of the municipal”

## X-04 (major)

- **Blinding status:** outcome-blind
- **Concern:** The 1992 comparison year already exposed households to a cadastral property tax, and the institutional description misidentifies the recipient of that year's receipts.
- **Reasoning:** The 1992 extraordinary property tax used cadastral assessments, and the law reserved the resulting revenue to the state. The paper describes the payment as going to municipalities and uses 1992 as a pre-reform reference for the accounts and in the annual Social Security pre-period. The distinction matters because 1992 may be a valid pre-period for municipal fiscal autonomy while already exposing households differentially to a tax burden linked to the same property stock. Referencing or pooling that year can absorb a first response to household taxation and weaken the interpretation of the 1993 change and subsequent lag.
- **Counterargument:** The distinction between a temporary central tax and permanent municipal autonomy supports 1993 as the municipal reform date. The main census baseline is 1991 and the tax-growth exposure begins in 1990. These choices protect those contrasts from directly using the pilot year as the baseline.
- **Suggested remedy:** Correct the account of the 1992 levy and show annual estimates using a pre-1992 reference, with 1992 displayed separately and omitted from the pooled pre-period as a timing check.
- **Source (manuscript, p. 4):** “collected only in 1992. The tax revenues went to municipalities, even though local governments could not choose the tax rate.”
- **Source (manuscript, p. 15):** “The omitted year is 1991 for the census variables and 1992 for the balance-sheet data.”
- **Source (manuscript, p. 4):** “As an initial test, the central government established a one-time LPT to be”
- **Source (manuscript, p. 4):** “collected only in 1992. The tax revenues went to municipalities, even though local governments”
- **Source (manuscript, p. 18):** “Next, we repeat the same estimation using the INPS dataset, which has 18 yearly data points”

## X-05 (major)

- **Blinding status:** outcome-blind
- **Concern:** The stated dates of later tax changes do not establish that the census estimates or the later annual dynamics isolate the 1993 reform.
- **Reasoning:** The municipal PIT surcharge was legally available from January 1999 and had actual municipal adoption before the 2001 census. The national main-residence exemption applied from 2008, while the paper dates the cancellation to 2007. A sustained adjacency contrast in local taxes pools revenue sources that can change differentially within provinces. The reported 1995–96 Social Security onset predates the surcharge, but that chronology leaves the 1999–2001 peak and both post-reform census observations open to co-exposure.
- **Counterargument:** The national municipal accounts may show a visible revenue change in 2002 and a downturn beginning in 2007. Those accounting dates can differ from statutory dates. The early annual employment response remains evidence against the surcharge explaining the entire labour pattern.
- **Suggested remedy:** Distinguish legal dates from the first observed revenue changes, show surcharge adoption or receipts by exposure group, and use the pre-1999 annual results to delimit the evidence specific to the earlier policy.
- **Source (manuscript, p. 6):** “Our results start before 2002, linking the estimated effects to the ﬁrst policy change.”
- **Source (manuscript, p. 32):** “may have decreased after the implementation of the PIT surcharge in 2002, and the cancellation of the LPT on main residences in 2007”
- **Source (manuscript, p. 5):** “further increased due to the introduction of a municipal surcharge on the personal income tax,”
- **Source (manuscript, p. 32):** “may have decreased after the implementation of the PIT surcharge in 2002, and the cancellation”
- **Source (manuscript, p. 8):** “The resulting dataset has ﬁve pre-LPT (1951, 1961, 1971, 1981 and 1991) and two”

## X-06 (major)

- **Blinding status:** outcome-blind
- **Concern:** The accounts and census sample flows leave open whether headline contrasts compare the same municipalities over time, particularly for public nursery provision.
- **Reasoning:** Using 2,442 municipalities as a complete-panel benchmark, code gives 12,210 possible pre-reform census records versus 11,874 used for women's participation, and 51,282 possible 1990–2010 accounts records versus 47,157 used for local taxes. The 1991–2011 nursery enrolment analysis uses 7,277 of 7,326 possible records. Within the post-reform accounts, the public nursery count has 17,326 records versus 28,430 for the presence indicator, a difference of 11,104. The figures establish departures from a rectangular panel under the stated nominal sample and years. They leave open which departures reflect narrower source coverage, inapplicable items, zeros, linkage failures, other exclusions or model-specific drops. If public nursery counts become observable when municipalities start reporting or supplying the service, the regression could describe a selected set of providers. Differential municipal losses or boundary changes could also affect the pre/post comparisons.
- **Counterargument:** The enrolment panel is close to the nominal rectangle, fixed-effect models can accommodate unbalanced data, and some detailed balance-sheet fields may be available for fewer years by construction. The ISTAT source harmonises changing boundaries for 1991–2011. These considerations reduce concern for enrolment but do not reconcile the detailed public nursery counts or establish consistent exposure linkage and composition across sources.
- **Suggested remedy:** Report eligible and analysed municipalities and records by exposure group and wave, with the reasons for the principal gaps. Clarify geographic harmonisation and the treatment of zero facilities versus unavailable counts. Show a common-coverage or consistently observed comparison where those distinctions could affect the headline estimates.
- **Source (manuscript, p. 16):** “Table 3. Trends Before the LPT Introduction.”
- **Source (manuscript, p. 21):** “Table 5. Effects of Fiscal Decentralisation on Municipal Spending and Services”
- **Source (manuscript, p. 21):** “Panel C uses dependent variables from balance sheets that are available only between 1998 and 2010”
- **Source (manuscript, p. 21):** “that are available every year between 1990 and 2010.”
- **Source (manuscript, p. 15):** “Our preferred speciﬁcation compares all 1,384 municipalities adjacent to the 314 locations”

## X-07 (major)

- **Blinding status:** outcome-blind
- **Concern:** The observed increase in nursery enrolment does not establish that public capacity expanded first or that the new users would otherwise have gone without formal childcare.
- **Reasoning:** Public nursery provision and spending are compared only after 1998. The pre/post enrolment model has one baseline wave, and the private-enrolment comparison is cross-sectional in 2011. For example, if target-adjacent municipalities already had more private enrolment before the reform, convergence by 2011 could coexist with some switching from private to public places. Increased parental employment can itself raise enrolment where working parents receive priority. These alternatives undermine the inference that public capacity expanded before the 1995–96 rise in covered employment and that new access explains the joint pattern.
- **Counterargument:** The increase in total enrolment and enrolment relative to the number of children under three supports increased formal use. Waiting lists, the age profiles, and the post-reform public provision differences are consistent with a supply response. The manuscript acknowledges the date limits, but still states that increased public provision translated into increased utilisation.
- **Suggested remedy:** Use pre-reform or early post-reform records on capacity or openings, and provider-specific enrolment or eligibility where available. Otherwise report the change in overall enrolment separately from the post-reform provision comparison and qualify the inferences about sequence and substitution.
- **Source (manuscript, p. 23):** “We now show that target-adjacent municipalities disproportionately expanded their provision of public nursery schools after the LPT.”
- **Source (manuscript, p. 23):** “Second, higher provision translated into higher utilisation.”
- **Source (manuscript, p. 23):** “the results suggest that the increase in attendance did not come from children who would otherwise have attended a private nursery school. In 2011, the only year in which this variable is available in the census,”
- **Source (manuscript, p. 20):** “Second, we observe changes in the type of spending for publicly provided services starting in 1998, when this information becomes available.”
- **Source (manuscript, p. 23):** “the increase in attendance did not come from children who would otherwise have attended a”
- **Source (manuscript, p. 23):** “In 2011, the only year in which this variable is available in the census”
- **Source (manuscript, p. 20):** “Second, we observe changes in the type of spending for publicly provided services starting in”
- **Source (manuscript, p. 32):** “expanded access required investments in infrastructure, which presumably needed a few”
- **Source (manuscript, p. 24):** “that the expansion of public nursery schools might have allowed some lower-income households”

## X-08 (major)

- **Blinding status:** outcome-blind
- **Concern:** Spending composition and administrative revenue per worker cannot establish that municipal waste fell.
- **Reasoning:** Revenue per administrative worker can rise through higher fees, greater service use or a smaller workforce. A higher spending share can result from reduced capital or administrative expenditure even without an increase in absolute resources devoted to the service. Neither quantity measures the cost of producing the same service at a given quality. The inference that waste fell therefore exceeds what these comparisons establish.
- **Counterargument:** The paper calls lower spending and the prioritisation of revenue-generating services a possible sign of efficiency, and the nursery enrolment outcome is a direct measure of service use. This combination makes an efficiency improvement plausible. Enrolment in one service does not establish equivalent quality or lower production costs for administration or for the municipal budget overall.
- **Suggested remedy:** Describe the expenditure and revenue changes as observed and qualify efficiency as an interpretation unless comparable outputs, costs or service quality can be shown.
- **Source (manuscript, p. 18):** “Our main ﬁndings suggest that ﬁscal decentralisation led to reduced waste and increased access to local services.”
- **Source (manuscript, p. 22):** “we ﬁnd that target- adjacent cities produced more revenues per public worker, even for services that experienced a decrease in spending.”
- **Source (manuscript, p. 21):** “Lower spending and the prioritisation of more lucrative services can be a sign of reduced waste and increased efﬁciency.”
- **Source (manuscript, p. 18):** “Our main ﬁndings suggest that ﬁscal decentralisation led to reduced waste and increased access”
- **Source (manuscript, p. 22):** “revenues per administrative worker were €258 higher (Table 5, panel C).”
- **Source (manuscript, p. 22):** “This increase came at the expense of the other two main sources of spending: capital investments and debt”
- **Source (manuscript, p. 3):** “lower budget, there is no evidence of a reduction in the quality of public services.”

## X-09 (major)

- **Blinding status:** outcome-blind
- **Concern:** The design estimates responses to a reform that simultaneously changed public finance and household tax burdens. It does not separately identify a childcare elasticity or exclude a household income response.
- **Reasoning:** Greater exposure can raise household property-tax liability as well as change local services. A small average bill relative to average income does not establish the differential burden for families near the decision to enter employment. Mothers with young children may have different extensive-margin responses from other residents even when liability is widespread. Municipal nursery enrolment also changes with demand and is not an independent policy assignment. Dividing the reported 5.1% participation increase by the reported 24% enrolment increase gives approximately 0.21, illustrating how the stated elasticity can arise as a ratio of reform responses even if other pathways are active.
- **Counterargument:** The manuscript acknowledges the higher household burden. The delayed labour response, concentration among younger women and larger effects in areas with more young parents all fit a childcare channel. Carta and Rizzica establish that cheaper childcare can affect participation in Italy using a distinct eligibility-based comparison. These points support plausibility but do not identify the share of this reform's effect attributable to childcare.
- **Suggested remedy:** Describe the elasticity as a ratio of reduced-form responses under an explicit mediation assumption, or omit the causal elasticity. Retain the household tax burden as a plausible pathway unless an exposure contrast separates it from service changes.
- **Source (manuscript, p. 26):** “the introduction of the LPT increased the total tax liability, because the PIT did not decrease accordingly.”
- **Source (manuscript, p. 27):** “such a small negative income effect should act mostly on the intensive margin (working hours).”
- **Source (manuscript, p. 27):** “Finally, we can directly estimate the elasticity of women’s labour-force participation to in- creased access to subsidised childcare.”
- **Source (manuscript, p. 24):** “viduals (3.4%) in 2001 and by 23 individuals (5.1%) in 2011.”
- **Source (manuscript, p. 23):** “enrolment in nursery schools increased by 2.5 children or 24% from the pre-LPT mean”
- **Source (manuscript, p. 27):** “A 1% increase in the number of pupils enrolled in nursery schools increased women’s labour force participation by up to 0.21%.”
- **Source (manuscript, p. 27):** “On average, residents owed €300 on their main residence or 0.9% of the average household income in 1991.”

## X-10 (major)

- **Blinding status:** outcome-blind
- **Concern:** The age and sex contrasts and observed wages are compatible with a change in offers or job composition at unchanged reservation wages.
- **Reasoning:** Firm counts do not measure vacancies, hiring or job mix within existing firms. The manuscript reports a shift toward services and local development programmes that can affect labour demand. Illustrative counterexample, assuming unchanged reservation wages and identical comparison outcomes: a treated cell has seven employed women, three paid €13,000 and four paid €18,000. Existing firms hire two additional women at €13,000, both willing to accept that wage before the reform. Code gives a median fall from €18,000 to €13,000 as employment rises. A similar offer-composition change can occur among entrants alone or in hourly wages. An age- and sex-specific shift in offers can survive city-year effects and the older-women and male comparisons. Italian temporary agency work was also introduced in 1997, close to the subsequent growth and peak, although it is too late to account for the reported initial 1995–96 change by itself.
- **Counterargument:** The paper acknowledges the age-specific exclusion assumption, tests older women, compares men, uses city-year effects and shows similar results for hourly wages and for entrants. The concentration in childcare-relevant ages and higher enrolment make a supply response plausible. The controls still allow an offer change affecting young women especially, and accepted wages remain outcomes conditional on employment.
- **Suggested remedy:** Qualify the reservation-wage conclusion as one interpretation of covered hiring and accepted wage patterns. If available, use pre-specified sector or employer hiring comparisons, or direct measures of job offers or reservation wages, to distinguish the alternatives.
- **Source (manuscript, p. 29):** “They isolate the effect of nursery schools if they are the only expanded municipal service that differentially affects women of different ages across treated and control municipalities.”
- **Source (manuscript, p. 31):** “these results hold if we compute median wages using only new entrants or reentrants into the labour market”
- **Source (manuscript, p. 33):** “they became more likely to enter the labour force, as their reservation wage decreased.”
- **Source (manuscript, p. 25):** “Overall, these ﬁndings suggest that the introduction of the LPT did not signiﬁcantly change the overall demand for labour.”
- **Source (manuscript, p. 25):** “In target-adjacent cities, we also observe a larger reallocation of workers from agricultural”
- **Source (manuscript, p. 22):** “Target-adjacent cities were 7.4 percentage points more likely to have programs for local economic development”
