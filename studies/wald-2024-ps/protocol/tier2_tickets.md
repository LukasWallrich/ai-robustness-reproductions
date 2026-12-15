# Retrospective diagnostics

Both tickets concern baseline concordance. Neither changes the locked checks or establishes which unpublished decisions the authors made.

## T2-01 · Figure 2 group boundary

Both reruns give a different lower experience bound from the text for the group where the unadjusted rates cross. Which years actually belong to the crossing group? Tabulate the released quintiles, compare them with the notebook's construction and the figure, and check the consequences of including the preceding year. Report the unadjusted probability differences with name-clustered intervals. This can locate the mismatch and assess its descriptive importance. It cannot explain the authors' wording or establish equivalence of rates.

## T2-02 · Mediation inference

The engine flags different method labels for the two indirect point estimates and excessive between-run differences for two bootstrap limits. Do the method tags account for the point-estimate flags, and what changes when only the interval type changes on the same draws? Compare the estimates, both intervals and their distances against the engine's tolerances, retaining the original classification. This isolates the role of interval type within a run. It cannot recover the original random stream or attribute any remaining between-run difference solely to the seed.

## Candidate review

PX-01 asks for both single-mediator models and the joint factorial model with binary choice. The independently locked T1-08 already reports all three. No extra diagnostic is needed. The prior reanalysis was available at lock, and T1-03 explicitly reconstructs its even-year exception. The prior report adds no distinct anomaly to investigate.

## T2-03 · Sensitivity to discrepant panel keys

The locked T1-04 reconstruction returned the expected row and name counts, but three keys did not match the released panel. The original punctuation rule drops a nonbreaking space present in the source and cleaned name. Do the focal estimates and their sensitivity to the service-start rule survive restoring the released spelling for these records? Require one-to-one agreement on all keys and model fields after the targeted correction. Compare the original and corrected fits and both clocks, with name-clustered intervals. This tests sensitivity to a specific discrepancy. It cannot resolve other identities, date appointments or replace the locked rebuild gate.

## T2-04 · Numerical derivative argument in the probability cross-check

The analytic estimates matched the independent predictions, but some standard errors missed the locked relative tolerance. The pinned `avg_predictions` wrapper accepts `numderiv` and appears to omit it from its call to `predictions`. Does the wrapper ignore the requested centred difference, and does forwarding that single argument restore agreement? Compare its Jacobian with the default and centred calls on identical inputs, verify a local forwarding wrapper against the underlying function, and rerun the same T1-03 check only if the defect is confirmed. Preserve the original failed diagnostics. This tests numerical validation only. It cannot support choosing a different model, loosening a gate or changing the standing of this separate check.
