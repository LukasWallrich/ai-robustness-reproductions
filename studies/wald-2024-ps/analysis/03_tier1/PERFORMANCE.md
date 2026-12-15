# Execution on openclaw

The host in `state/pipeline.json` has four cores and 15.5 GiB of RAM. I used the study R 4.5.3 library and one OpenBLAS thread per process. Before the full runs I ran `pilot.R` by hand from the study root. It reads the Step 2 synthetic survey (413 retained) and evaluates only the fixture-generation block of `recheck_blockers.R` (5,011 rows). Times below are seconds for one serial unit, before caching. VmHWM is the running process high-water mark in MiB, so later units inherit earlier peaks. The parallel workers peaked at 387 MiB each. No model requires compilation. Setup below measures per-unit preparation. The sample column includes lavaan parsing, fitting and 60 serial draws, or one deterministic field fit. For the bridge, fitting and summarising are in the same call.

| Unit | Setup | Sample | Post-process | JSON write | Peak MiB | Projected seconds per 5,000 |
|---|---:|---:|---:|---:|---:|---:|
| T1-02 omit fewest rows | .001 | .128 | .000 | .009 | 291 | — |
| T1-02 omit most rows | .000 | .210 | .000 | .017 | 291 | — |
| T1-02 HC3 | .000 | .068 | .200 | .005 | 306 | — |
| Shared survey anchor | .000 | 1.949 | .022 | .005 | 372 | 162 |
| T1-05 synthetic exclusion | .001 | 1.866 | .005 | .004 | 373 | 156 |
| T1-07 contrast | .000 | 1.850 | .046 | .008 | 373 | 154 |
| T1-07 replicate | .000 | 1.861 | .018 | .010 | 373 | 155 |
| T1-07 four items | .000 | 1.856 | .005 | .005 | 373 | 155 |
| T1-07 omit skills | .000 | 1.864 | .006 | .005 | 373 | 155 |
| T1-08 bridge | .000 | .025 | .000 | .001 | 373 | 2 |
| T1-08 joint | .000 | 2.178 | .007 | .009 | 373 | 182 |
| T1-08 self | .000 | 1.942 | .006 | .005 | 373 | 162 |
| T1-08 others | .000 | 1.876 | .005 | .005 | 373 | 156 |
| T1-08 second stage | .000 | 2.319 | .006 | .006 | 379 | 193 |
| T1-09 choice order | .000 | 5.287 | .008 | .009 | 379 | 441 |
| T1-09 belief order | .000 | 5.558 | .008 | .009 | 379 | 463 |

The survey fits project to about 42 minutes serially with a shared anchor. The longest path across four independent workers is about 14 minutes for the core and separate batches together, allowing for contention. At 10,000 draws a unit costs roughly twice as much. The two 50,000-draw fits, if triggered, add about 26 minutes running together. Scaling the omission fits by row count gives 0.7–1.1 seconds per runner, about 20 seconds across three workers for 54 runners. The remaining deterministic checks include state CR2, the probability gradient cross-check and the source panel rebuild. Allow several additional minutes, especially for numerical differentiation. These are projections for Tier 1 only.

I parallelised independent units and their post-processing with forked workers. Each bootstrap remains serial, with the locked RNG and an explicit seed immediately before each call. The same survey frame and model strings are shared. Full lavaan fits are cached by data, model, group, seed, draw count, function body, lock and plan digests under ignored `checkpoints/`. Only complete files are renamed into place. Identical full-sample anchors and unchanged exclusion samples can therefore be reused. No bootstrap setting changes. On the pilot the uncached serial batch took 31.319 s and the parallel batch with checkpoint writes took 10.428 s. R's `identical` passed for every summary and every lavaan draw matrix, the reloaded anchor and the free-parameter draws with and without the added contrast. The pilot also checks the normal and percentile endpoint reconstruction used for the block jackknife against lavaan. The normal interval uses the product of mean paths for the bias correction and the sample covariance of defined effects for the standard error.

The field fits use the pinned `miceadds` helper, which calls `sandwich::vcovCL` with a single cluster vector. I checked the pinned code before fitting. GLMs get HC0 and the cluster multiplier G/(G − 1) without an additional observation-count adjustment. The direct backend comparison is saved in T1-01.

## Execution notes

The full run used the four cores for independent units across checks when available, preserving the serial order inside each bootstrap. The two order models ran concurrently for about ten minutes in total. The signed decision contrast and all three other core results were regenerated with the same SHA-256 digests. One interruption in the broader T1-05 exclusion fit left a pending record. The same seed and 5,000 draws were rerun from the start, without a statistical fallback.

For T1-03, the numerical check evaluates each gender at years 1–5 and 10, the rows that enter G and the telescoping contrast S. Expanded columns permit fractional state indicators at means. For numerical differentiation only, each column is divided by its maximum absolute fitted value and the covariance is transformed accordingly. The fitted linear predictors are checked before the gradients are converted back to the original units. The unscaled and scaled implementations gave identical analytic estimates and intervals, but the requested centred-difference setting did not reach the prediction routine. See T2-04 and the dated amendment. The spline fallback was triggered separately by a completed fit with an excessive spline interaction standard error.

The panel rebuild expands the observed terms directly and uses grouped cumulative histories and race joins in place of repeated full-table scans. The notebook's role dictionary, named corrections and collapse rules run from the original source. The strict comparison retains an unmatched key as a failed gate. T2-03 is the only run that restores the released spelling.
