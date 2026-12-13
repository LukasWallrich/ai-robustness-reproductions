# Data-aware diagnostics

All tickets below are separate from the locked checks and labels. Only the
first concerns concordance.

## T2-01 · Lower credible limit in Experiment 2b

The recode alone misses the printed lower limit of δ for the minority colour.
Does changing only posterior simulation reproduce the two numerical limits?
On the native centred participant vector and the same fitted Bayes factor,
compare the native stream with the recode's four streams and burn-in. Report
quantile MCSEs and an approximate Monte Carlo interval for their difference.
This can isolate simulation variability in the reruns. The authors' actual
draws and numerical precision before rounding remain unknown.

## T2-02 · Response format by generator (PX-03)

The paper compares separate tests when discussing differences between formats.
How much lower is repetition in choices than in judgements, and does the
gap change with the generator? Use participant deviations in Experiment 1
and the equally weighted common component in Experiment 2. Report choices
minus judgements in each experiment and the latter contrast minus the former
with independent-group Welch–Satterthwaite intervals. These describe cohort
differences in percentage points. They cannot identify an effect of format
or a stage in the decision process.

## T2-03 · All-minority histories (PX-10)

The paper attributes the Experiment 2b minority-colour result mainly to runs
of eight despite the low probability of such trials. Does the estimate persist
when they are omitted? Count observations and participants by streak, compare
participant means against 40% before and after removal, and give paired
changes with 95% t intervals on common participants. Report any loss of
participants. This checks direct arithmetic leverage. It cannot establish
carry-over, suspicion, or the origin of a response.

## Post-lock review

- PX-01 concerns the unobservable decision stage. T1-01 tests the mappings.
  Neither it nor T2-02 can distinguish belief from reporting mechanisms.
- PX-02 is covered by T1-08's restriction and within-colour slopes.
- PX-03 led to T2-02.
- PX-04 is covered by T1-03's contrast and level component.
- PX-05 concerns the wording of the abstract. The majority-colour result
  appears in the anchor and T1-02. The plan already flags the inconsistency.
- PX-06 is covered by T1-01's two cutoffs and repeated tie draws.
- PX-07 requires worker identifiers and recruitment records absent from the release.
- PX-08 is covered by T1-05's weights, common histories, and trial-order model.
- PX-09 is addressed by T1-06 for individual samples. The between-group rank
  result describes a location shift under the common-shape assumption.
  There is no separate median claim in the locked between-group comparison.
- PX-10 led to T2-03. The design calculation in the shortlist does not tell
  us how many such trials actually occurred.

Prior knowledge was available before locking. The reversal, slope, and
median concerns informed T1-03 and T1-06 to T1-08. New belief models and
external participants fall outside these diagnostics. No confirmed software
bug prompted a workaround at registration.

## T2-04 · Sampling cross-check in Experiment 2

The locked k = 5 minority-colour simulation misses its integrated mean by
slightly more than three Monte Carlo standard errors. The paired bootstrap
interval for the experiment clears the decision thresholds, so the precision
fallback does not apply. Does an independent implementation recover that
gap? Recreate the locked seed stream with the same file order and compute
the minority mean as a weighted trial sum. Compare the result with the
saved simulation, calculate the exact Bernoulli Monte Carlo standard error,
and report a 95% Monte Carlo interval for the discrepancy. Repeat the
mean-only diagnostic on a separate block of 1,000 seeds (800001–801000).
This can detect aggregation errors and assess the size of simulation noise.
It cannot prove the cause of a random fluctuation, replace the locked
stream, or restore eligibility to the cell.
