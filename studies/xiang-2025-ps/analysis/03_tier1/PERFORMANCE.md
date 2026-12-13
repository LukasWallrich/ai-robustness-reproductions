# Synthetic timing and equivalence checks

I ran the pilot scripts by hand under the pinned R runtime on openclaw
(4 cores, 15.5 GiB), with one BLAS thread. Inputs were the small and full
files in review/step2_synthetic. Times are seconds. The scripts report
elapsed time by phase and the process high-water mark from /proc. GNU time
also records the largest individual process including compiler children.
The pilots are excluded from replay.

## Simulation, posterior, and resampling pilots

No compilation was needed. The table shows sampling or resampling at one
and four workers, post-processing, JSON writing, and peak parent RSS in MiB.
For the very short Gibbs calls each entry is a single 10,000-draw chain.
Each row gives small / full timings. Values of zero are below timer resolution.

| Unit | Serial | Four workers or single chain | Post | Write | Peak |
|---|---:|---:|---:|---:|---:|
| T1-01 mapping, 24 draws | .566 / .669 | .328 / .405 | .273 / .287 | .003 / .004 | 292 / 298 |
| T1-01 ties, 24 draws | .532 / .651 | .349 / .399 | 0 / 0 | .012 / .001 | 292 / 298 |
| T1-02 judgement | | .018 / .005 | .001 / .003 | 0 / .001 | 293 / 298 |
| T1-03 common component | | .009 / .005 | .001 / .001 | .001 / .003 | 293 / 298 |
| T1-04 two samples | | .006 / .006 | .001 / .001 | 0 / .001 | 293 / 298 |
| T1-05 shifts, 40 pairs | 1.078 / 2.423 | .686 / 1.010 | 0 / 0 | .001 / 0 | 292 / 298 |
| T1-06 minority, 40 | .441 / .779 | .463 / .436 | 0 / .001 | 0 / 0 | 292 / 298 |
| T1-06 designed, 40 | .452 / .729 | .799 / .415 | .001 / .001 | .001 / 0 | 292 / 298 |
| T1-08 restricted | | .006 / .005 | .001 / 0 | 0 / .001 | 293 / 298 |

The full pilot peaked at 305,468 KiB per process. Even charging five
processes for all shared pages gives under 1.6 GiB. Scaling the full-size
batches gives about 120 s for the primary T1-01 simulations plus the
backend and native rerun, 253 s for T1-05, and 436 s for all four T1-06
series. Extending all six mappings would add about 910 s. These estimates
include repeated worker startup. T1-02, T1-03, T1-04, and T1-08 each need
under a second for posterior draws. Allow another 15 s combined for
integrals and clustered regressions based on the full Step 2 timings.

I cached row indices by condition and participant and parallelised complete
replicates, including the Bayes-factor calculation. The bootstrap workers
receive indices drawn serially under the locked seed, with counts and
participant-by-streak means precomputed. Both Wilcoxon estimates still
come from the original R function. For both data sizes, identical() passed
on every simulated mean, Bayes factor, and bootstrap contrast against one
worker (uncached tapply aggregation for the simulations). Both colours
use the same bootstrap replicate indices. The prior, resampling counts,
and all statistical gates remain fixed.

## Native anchor and quadratic fit

A 160-iteration, four-chain synthetic quadratic pilot used 135 / 685
participant-streak rows. Cold compilation took 87.698 s. With a cached
full-size model, serial sampling took 11.797 s and parallel sampling 6.098 s
including RStan setup. Post-processing took 1.289 / 1.268 s and writing
.003 / .003 s respectively. For the small data the brms default prior
constants differed, so the two cold calls took 88.177 / 98.247 s including
compilation, .309 / .292 s to summarise and .012 / .002 s to write.
The R process peaked at 1,721,524 KiB. Allow 5 GiB for compilation.

The complete draw matrices matched exactly across core settings for each
size, but the R random state afterwards differed on both. Thus the native
anchor keeps serial chains in the original script order to preserve the
tie vector. Only the Experiment 1b model precedes the tie draw. The
Experiment 3 model runs at the end, as released. I budgeted 2 cold builds
and about 440 s of sampling (11.797 × 6000 / 160), plus 30 s for summaries
and export. The same run supplies the T1-01 anchor and T1-07 vertex.

## Two-line fits

The full-size piecewise pilot reused compiled Stan code in .507 s. With
685 cells, the 160-iteration fit took 12.083 s serially and 7.821 s with
four workers, 1.437 / 1.424 s to summarise, and .003 / .004 s to write.
With 135 cells the two cold calls took 96.262 / 107.009 s including
compilation, .320 / .306 s to summarise, and .003 s to write. The combined
pilot peaked at 4,220,992 KiB for the compiler and 1,721,524 KiB for R.
Allow 9 GiB for the parent plus four chains. Short-chain diagnostic
warnings are expected. No pilot determines a fallback. Serial and parallel
draw matrices were identical on both inputs. R's subsequent RNG state
differed, which is immaterial here because each fit starts with seed 1.

The native Stan object is made available to RStan for source-matched reuse.
The two slopes, indicator, and breakpoint enter via design matrices.
The neighbouring knots and any gated refit use direct brms calls with the same
compiled model. Extrapolating the entire parallel pilot call including setup
gives a conservative 587 s for three fits and 391 s for a possible refit
before allowing for the smaller steps at higher adapt_delta. The full
Step 2 timings suggest substantially shorter runs once setup is amortised.

## Counting ranks in the bootstrap

A second pilot (pilot_bootstrap.R) compared the unmodified stats call
with a private copy of its default method using a faster frequency table.
That method in R 4.5.3 calls table only on ranks. Every average rank is
a positive integer or half-integer. Tabulating double the ranks and
discarding empty bins yields the same ordered counts, without formatting
rank labels. Only those counts enter the tie adjustments. The method body,
zero removal, continuity correction, root search, confidence limits, and
defaults are unchanged. This substitution is local to resampling. Anchors
and alternatives use stock stats.

For each of the five series, 80 of 80 resampled contrasts matched bit for
bit on each synthetic size, including the joint shifts with recomputed
weights. The only small-sample warnings concerned exact tests with ties.
No compilation was needed. Times below are small / full in seconds.

| Series | Stock serial | Optimised parallel | Post | Write |
|---|---:|---:|---:|---:|
| Shift pair | 2.165 / 5.571 | .324 / .508 | .002 / 0 | .003 / 0 |
| Experiment 1b | .906 / 1.441 | .181 / .220 | .001 / 0 | .001 / 0 |
| Experiment 2b minority | .911 / 1.555 | .196 / .237 | .001 / 0 | .001 / .001 |
| Experiment 3 | .910 / 1.567 | .207 / .213 | .001 / 0 | 0 / .001 |
| Experiment 2b majority | .905 / 1.487 | .195 / .234 | 0 / 0 | .001 / .001 |

Parent RSS reached 297,884 / 300,844 KiB. The new projections are 64 s
and 113 s for T1-05 and T1-06, respectively, at 10,000 resamples per series.

T1-01 can compute the seven independent primary batches while the native
anchor finishes. I used two workers alongside the two serial builds in this
run. Replay uses four after the anchor. Each batch uses the same indexed
seeds and is cached in a private stage keyed to the input and code. The
stage also holds the original tie vector, the state before the minority
posterior draw, and the compiled Experiment 1b model. The replay wrapper
discards the stage on exit. The native script runs in its original order,
with assignments copying the tie vector and RNG state in memory, and the
export appended after both fits. No posterior seed is reset in this native
path. The separate check-level posterior calls all reset to 246.

The supplementary small-data pilot (pilot_reuse.R) separated compilation
from sampling. Both designs generated identical Stan source. One build took
143.915 s under concurrent load with a 3,391,992 KiB process peak. The
quadratic and two-line calls took 3.633 / 6.326 s, summaries 1.091 / .355 s,
and JSON writes .035 / .003 s. The updated neighbouring knot took 2.508 s
versus 4.137 s for a direct refit. The full draw matrices were identical.
The peak R process was 1,523,616 KiB. Reading cached primary simulation
batches back also preserved every entry exactly.

The first full two-line process received SIGTERM during sampling and left
T1-07 pending. I reran the same fits with the same seeds. The driver now
saves each completed summary atomically in the private stage, using the
source-matched native Stan object for each direct call. This releases the
previous large draw object between knots. The synthetic direct-versus-update
comparison above verifies this execution change. No statistical fallback
was taken because of the interruption.
