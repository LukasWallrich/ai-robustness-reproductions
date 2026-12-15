# Amendments

## 15 December 2026 · T1-03 numerical verification, for Step 4B audit

The initial results were visible before this implementation change. In marginaleffects 0.23.0, `avg_predictions` accepts `numderiv` but omits it when calling `predictions`. The probability cross-check therefore used the default forward difference despite requesting a centred difference. Several standard errors failed the registered relative tolerance. T2-04 records a controlled comparison on a fixed fit and the complete check before and after the change.

In `analysis/04_tier2/derivative.R` a local copy of the pinned wrapper passes its existing `numderiv` argument through to `predictions`. The installation stays unchanged. Both runs use the same expanded design and covariance expressed in the same units for numerical differentiation. The analytic predictions, gradients, standard errors, intervals, data, model, estimand, spline fallback and acceptance threshold remain fixed. Only the independent numerical verification changes. The result file retains the original run under `pre_workaround`. The fixed calculation supplies the evaluated T1-03 result, which remains separate from the claim verdicts.

Step 4B should check the isolated argument change, the Jacobian comparisons and equality of the analytic results. The locked plan and rule files remain unchanged.

The maximum relative discrepancy fell from 4.09 × 10⁻⁵ to 7.38 × 10⁻⁹ against a tolerance of 10⁻⁶. All eight cells passed after the repair. The maximum absolute difference across the saved anchor and alternative estimates, standard errors, intervals and p-values was zero.
