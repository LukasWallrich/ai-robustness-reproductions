# Synthetic pilots before Tier 1

On 12 December 2026 I used the pinned R prefix in env/ENVIRONMENT.md to run
`analysis/03_tier1/pilot.R` by hand on review/step2_synthetic/synthetic_CR.csv.
The machine recorded in state/pipeline.json is openclaw (four cores, 15.5 GiB).
OpenBLAS and OpenMP each used one thread. The pilot needs no compilation (0 s
for each row). Setup includes design construction or convolution. Sample includes
random draws, post includes scoring or refitting, and write serialises pilot
values to temporary JSON. Durations are wall seconds at millisecond resolution.
Peak is the running process high-water mark in MiB from /proc/self/status,
including package loads and earlier rows. The reference column times direct
calculation on the same stream. Each pair of countries spans the smallest
and largest synthetic samples for that operation.

| Operation | Country | Setup | Sample | Post | Write | Peak | Reference | Max absolute difference |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| T1-01 intervention, 100 | sa | .017 | .002 | .017 | .011 | 203.9 | .119 | 1.89e-15 |
| Intervention | pn | .007 | .001 | .004 | .016 | 217.7 | .105 | 2.11e-15 |
| T1-01 CRT, 100 | au | .004 | .002 | .003 | .001 | 217.7 | .077 | 9.37e-17 |
| CRT | ar | .004 | .002 | .003 | .001 | 217.7 | .071 | 1.01e-16 |
| T1-06 splits, 100 | sa | .001 | .010 | .000 | .001 | 217.7 | .016 | 0 |
| Splits | pn | .001 | .003 | .000 | .000 | 217.7 | .010 | 0 |
| T1-04 crowd, 200 at k=1 | au | .000 | .004 | .048 | .004 | 217.7 | .116 | 1.11e-16 |
| k=10 | au | .000 | .007 | .060 | .004 | 217.7 | .112 | 1.11e-16 |
| k=15 | au | .000 | .004 | .059 | .005 | 217.7 | .113 | 1.11e-16 |
| k=50 | au | .000 | .013 | .066 | .006 | 217.7 | .124 | 1.11e-16 |
| k=1 | ar | .000 | .001 | .038 | .004 | 217.7 | .108 | 1.11e-16 |
| k=10 | ar | .000 | .003 | .055 | .004 | 217.7 | .147 | 1.11e-16 |
| k=15 | ar | .000 | .005 | .060 | .005 | 217.7 | .115 | 1.11e-16 |
| k=50 | ar | .000 | .013 | .066 | .007 | 217.7 | .123 | 1.11e-16 |
| T1-04 pair bootstrap, 1,000 at k=10 | au | .026 | .014 | .000 | .001 | 217.7 | .016 | 2.22e-16 |
| k=15 | au | .005 | .014 | .003 | .001 | 217.7 | .016 | 2.22e-16 |
| k=10 | ar | .004 | .013 | .000 | .001 | 217.7 | .015 | 2.22e-16 |
| k=15 | ar | .005 | .013 | .000 | .001 | 217.7 | .015 | 2.22e-16 |

## Projection and implementation

The plan fixes a single serial stream per stochastic step. The parent generates
all draws in order. Only deterministic work uses four forked workers, with
worker seeding disabled. The pilot compared serial and parallel refits and AUC
scoring on the same inputs. Results and ending generator states were identical.
All direct comparisons in the table also left identical generator states.
The pilot resets its own test stream for comparisons. Production uses the
registered seeds and full counts.

* T1-01 needs 112 sets of 2,000 weighted fits. Direct weighted QR would take
  about 11–14 minutes after scaling row counts by approximately 3.5 for
  Accuracy and 6.5 overall. Sum the per-headline cross-products weighted by
  their draw counts, then solve the same least-squares equations. Reuse the
  joint intervention fit across both arms and denominator variants. At about
  .003–.004 s per 100 warm refits this is about 7–9 s serial plus setup,
  anchor fits, diagnostics, and process overhead. Allow 30–60 s overall.
* T1-04 has 800,000 package scores. At .11–.15 s per 200 draws direct
  sampling with rank scoring would take 7–10 minutes. Step 3's consecutive
  sample.int draws per headline give identical means to repeated sampling.
  Score with AUC itself for all sizes. Serial sampling costs about 30–40 s,
  scoring about 4 minutes serial or a minute on four cores. Allow 2–3 minutes
  including forks and the 16 sets of 10,000 stratified draws (about 3 s).
  Multiplicity products reuse the exact pair matrices for the latter. The
  independent verification, if triggered, uses the validated direct score
  and adds about 3–6 s per 100,000 draws at target sizes.
* T1-06 caches participant sums and counts for the two veracities. The
  direct check recalculates both means on rating rows. At most .010 s per
  100 splits × 32 batches × 9 for larger groups gives about 3 s for splits.
  Allow 10 s with headline aggregation. Parallelising the serial draws would
  change the stream.

The synthetic peak scaled by the overall row ratio is about 1.4 GiB.
Even five such process images would total about 7 GiB. Forked workers
share read-only pages. Crowd scores are processed one country at a time.
No pilot or timing measurement is needed during replay.
