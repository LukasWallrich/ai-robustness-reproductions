# Data-aware diagnostics

Registered on 12 December 2026 after baseline concordance. These diagnostics have no vote in Tier 1.

## T2-01 — Pooling, ratio errors, and the signed test

**Trigger.** Concordance flags the sign of the individual-responsibility test, different estimation methods across fits, and discrepancies in intervention estimates and heterogeneity.

**Question.** How much of the disagreement can we reproduce by varying the pooling method alone, then the variance of each country ratio, and the interval method for heterogeneity? Does taking the absolute value alone recover the printed test? Retain the translated country inputs, cross DL and REML with each available variance specification, and compare each fitted estimate and interval with the independent recode. Compare gamma and Q-profile limits on the same inputs. Check method labels separately from numerical agreement.

**Scope.** This can isolate consequences of these choices, including the interaction between pooling and ratio uncertainty. It cannot identify which display the authors used, validate a particular heterogeneity estimator, or assign residual numerical differences to rounding or covariance repairs without further evidence.

## T2-02 — Screening and crowd thresholds

**Trigger.** The recode reallocates some starts between screening and no ratings. It also searches for the first crowd size meeting a chosen definition of “almost all”, whereas the anchor evaluates the published grid positions.

**Question.** Do the same respondents contribute ratings under the two rules for screening? On the fixed anchor simulation grid, how do the first qualifying sizes for 13, 14, and 15 countries compare with the reported size and the recode's 14-country rule? Give the corresponding order statistics and conditional Monte Carlo intervals.

**Scope.** This checks counting conventions and threshold selection while holding the underlying data or simulation fixed. It cannot recover missing survey events, define the authors’ intended count, or infer deployment performance. Intervals for a selected country at a selected grid point describe simulation error conditional on that selection.

## T2-03 — Completeness of the rating task

**Trigger.** PX-08 identifies incomplete rating sets and potential differential loss before or during the task. The two screening definitions also place different numbers at risk.

**Question.** Do the focal intervention estimates survive excluding participants with partial ratings? Refit the translated models among complete responders and report both pooled relative effects with their original and delta-method intervals, beside the full-sample results. Summarise observed losses by arm.

**Scope.** The restriction checks sensitivity to partial records. Conditioning on completion can itself select participants. Neither the restricted analysis nor the arm counts identify missing outcomes or restore randomisation among completers.

## Post-lock triage

| Candidate | Disposition |
| --- | --- |
| PX-01 | Separate arms preclude identifying within-person recognition and sharing. No joint outcome or agreed thresholds exist. |
| PX-02 | T1-06 already examines raw and within-veracity associations. A different comparison task and process measure would be needed to separate mechanisms. |
| PX-03 | T1-06 already splits Sharing and uses absolute effects. |
| PX-04 | The exploratory national moderator fits lack released code for a faithful comparison. |
| PX-05 | Transport to national populations needs sampling information and education targets absent for some countries. |
| PX-06 | Post-task measurements cannot identify pretreatment strata. Arm differences alone would leave this unresolved. |
| PX-07 | Vaccination intentions are outside the focal claims. These data lack a randomised misinformation exposure. |
| PX-08 | T2-03 checks complete responders. T1-02 already reports the country and arm flow. |
| PX-09 | T1-01 records participant and rating counts by country and model after listwise deletion. The release lacks item-level CRT answers. No affected CRT records can be identified from inconsistent printed totals alone. |
| PX-10 | The translation documents outcome-specific standardisation. T1-06 reports the common-scale gaps by country. |

Prior knowledge was open at registration. The competing-interests correction changes no empirical input. The earlier reproduction's Stata edits and participant-only clustering do not establish a software defect here. The original two-way specification runs in translation. T1-07 addresses the raw contrasts, and trial order is unavailable.
