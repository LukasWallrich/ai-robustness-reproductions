# Execution on openclaw

Four cores, 15.5 GiB RAM, single-threaded BLAS and OpenMP, pinned study R. Run the pilots manually from the study root with the environment exported as in analysis/run.sh and Rscript --vanilla analysis/03_tier1/pilot.R followed by mm or paths. They call only the Step 2 synthetic generator, with the same full-size samples and seeds as its benchmark. Times below are seconds. No model compilation is required (zero seconds throughout). Peak resident memory comes from Linux VmHWM in MiB, cumulative per process, including shared pages. Zeros for timing denote less than a millisecond.

## Participant deletions (T1-01)

Four deletions per unit. Sample time includes fitting. Post-processing and JSON writing are for the four-deletion summary. The pilot compares serial fits with four workers on identical deletions. Every coefficient, variance component, singularity indicator, and optimiser selection was identical. Independent deletions run in parallel, sharing the prepared rows and full fits. A manual run can checkpoint each block in a fresh ignored directory under analysis/03_tier1/checkpoints via TIER1_CACHE. Replay computes from scratch.

| Unit | Serial | Parallel | Post | Write | Parent peak | Largest worker |
|---|---:|---:|---:|---:|---:|---:|
| Experiment 2 state qualifier | 0.411 | 0.241 | 0.019 | 0.002 | 372 | 359 |
| Experiment 1 mind-wandering | 7.839 | 2.414 | 0 | 0.001 | 374 | 361 |
| Experiment 1 RT | 2.865 | 1.046 | 0 | 0.001 | 418 | 405 |

Using the binary timing for three states, RT for one, and the qualifier for the other three gives about 22 serial minutes or seven parallel minutes for 183 sets of deletions. Optimiser retries, other mixed fits, and host contention can increase this. Even summing the five process peaks gives about 2 GiB.

The first implementation missed the parentheses in the lme4 boundary message. The first study run was interrupted during the deletions and marked pending. Its completed and partial results were discarded. The revised gate accepts the singular message as specified, and the full grid was restarted in a fresh directory. A repeat synthetic pilot with the corrected gate again gave identical serial and parallel results. Respective serial/parallel, post, write, parent/worker peaks were 0.347/0.185, 0.018, 0.002, 372/359 for the qualifier, 2.242/0.814, <0.001, 0.002, 374/360 for MW, and 2.862/1.313, <0.001, 0.002, 416/403 for RT. No statistical fallback was triggered by the interruption.

## Path bootstraps and deletions

The paths pilot covers every outcome in both experiments with 12 draws per unit, including the order products and the complete set of lagged regressions. The serial version rebuilds the eligible designs, participant means, category mappings, and pair tables. The parallel version prepares each once and indexes the same blocks on every draw. All values on every draw passed R identical(), including invalidity indicators. Fitting uses the matrix engines of lm and glm, sharing the outcome fit across serial orders, and computes each pooled product once for all comparisons. Serial generation of index matrices follows the Step 2 audit (one draw per matrix row). Parallelism does not change streams. Summaries are dispatched by outcome. Writing measures a pilot JSON summary, excluding pilot generation.

| Experiment and unit | Serial | Parallel | Post | Write | Parent peak | Largest worker |
|---|---:|---:|---:|---:|---:|---:|
| 2 RT | .349 | .087 | .005 | .001 | 129 | 119 |
| 2 MW vs ED | .544 | .159 | .003 | .016 | 132 | 121 |
| 2 MW vs TF | .709 | .203 | .002 | .001 | 132 | 121 |
| 2 lags | .288 | .160 | .002 | .001 | 138 | 128 |
| 1 RT | .379 | .077 | .002 | .001 | 138 | 127 |
| 1 MW vs ED | .714 | .190 | .002 | .001 | 138 | 127 |
| 1 MW vs TF | .986 | .272 | .002 | .001 | 139 | 129 |
| 1 lags | .364 | .115 | .002 | .001 | 140 | 129 |

The units pilot additionally measures individual families on 24 draws or deletions. The table gives the light continuous and heavy binary units by model workload. Startup and scheduling affect these short timings. All 30 comparisons across both experiments and all outcomes were identical.

| Family | Experiment and unit | Serial | Parallel | Post | Write | Parent peak | Largest worker |
|---|---|---:|---:|---:|---:|---:|---:|
| Row anchor | 2 RT | .137 | .112 | .008 | .004 | 129 | 119 |
| Row anchor | 1 MW vs TF | .363 | .149 | .001 | .001 | 142 | 122 |
| T1-03 | 2 RT | .190 | .077 | .001 | .017 | 130 | 119 |
| T1-03 | 1 MW vs TF | .361 | .150 | .001 | 0 | 142 | 122 |
| T1-03 deletion | 2 RT | .078 | .066 | .018 | .005 | 131 | 120 |
| T1-03 deletion | 1 MW vs TF | .392 | .144 | 0 | .004 | 142 | 122 |
| T1-04 | 2 RT | .081 | .094 | .002 | .001 | 130 | 119 |
| T1-04 | 1 MW vs TF | .472 | .182 | .002 | .001 | 142 | 126 |
| T1-09 | 2 RT | .071 | .066 | .001 | .001 | 131 | 120 |
| T1-09 | 1 MW vs TF | .320 | .138 | 0 | .001 | 142 | 124 |

The combined timings project to 30 serial minutes or 8.8 parallel minutes for 5,000 draws, including lags. Add about 3 seconds for product deletions and allow extra time for generating indices and writing. If both experiments extend every voting fit, allow about 29 parallel minutes for paths including the original lag batch. The initial integer matrices use roughly 0.5 GiB shared across workers, and a 15,000-draw extension adds at most about 0.9 GiB per experiment. Even allowing four private copies of the working sets leaves headroom on this host. Completed blocks may be reused only with unchanged inputs and code. Replay never loads checkpoints.

Only Experiment 2 in T1-09 triggered the extension. T1-09 retains both the original T1-03 result and the pooled comparator on the extended draws. I regenerated the summaries from the same saved draws to include both comparisons. For the non-voting serial decomposition in T1-04, both readings of the middle path are shown. T1-05 uses the pooled within-person SD on all probes, recalculated for each participant draw.

## Diagnostic decomposition

After all Tier 1 results were saved, the decomposition pilot ran 48 synthetic participant draws per experiment. The serial and four-worker coefficient and contrast vectors were identical. For Experiment 2, the serial/parallel sample times were 0.114/0.069, post 0.003, write 0.002, peak parent/worker 131/120 MiB. For Experiment 1 they were 0.117/0.087, post 0.003, write 0.016, peak 132/121 MiB. The parallel projection is about 16 seconds for both experiments together with 5,000 draws each.
