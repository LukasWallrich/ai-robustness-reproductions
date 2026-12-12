# Bootstrap pilot

On 12 December 2026, before fitting the corresponding study models, I ran each check separately on the Step 2C worker fixture and on the full-size fixture from the same constructor (seed 2027). The joint draw is the unit of work. All arms and equations use the same indices. The small and full fixtures bracket the sample sizes. The host in `state/pipeline.json` is openclaw with four cores and 15.5 GiB of RAM. These estimates use one process and one BLAS thread.

Each time is elapsed seconds for 200 pilot draws. Base R uses precompiled least squares, so there is no compilation phase. Peak resident memory covers the whole fresh R process, including the reference run. The projection multiplies the sampling time by the ratio of registered to pilot draws and adds one post-processing and write pass. These are bootstrap estimates, excluding process startup, fixture setup and deterministic fits. Post-processing includes percentile summaries and, where relevant, Fieller sets. The pilot writes a temporary summary in the ignored checkpoints directory and removes it.

| Check | Rows | Compile | Reference | Sample | Post-process | Write | Peak MiB | Full draws | Projected s |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| T1-02 | 186 | 0 | .394 | .037 | .006 | .011 | 120.4 | 5,000 | .942 |
| T1-02 | 944 | 0 | .491 | .069 | .003 | .015 | 107.2 | 5,000 | 1.743 |
| T1-04 | 186 | 0 | .549 | .049 | .025 | .013 | 121.5 | 20,000 | 4.938 |
| T1-04 | 944 | 0 | .681 | .080 | .028 | .014 | 103.5 | 20,000 | 8.042 |
| T1-06 | 186 | 0 | .547 | .045 | .006 | .012 | 120.7 | 5,000 | 1.143 |
| T1-06 | 944 | 0 | .676 | .079 | .003 | .015 | 102.2 | 5,000 | 1.993 |

The full-size projections total about 12 seconds. I cached the condition design matrix and used `lm.fit` on resampled rows to avoid repeated formula processing. I compared every returned draw against formula-based `lm` after resetting the specified seed for each implementation. The maximum absolute difference was zero in all six runs. No parallel streams, changes to the statistical procedure, or further optimisation were needed. The production runner uses the locked success thresholds and counts. The pilot never contributes evidence.

To repeat from the study root, run

```bash
export R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" OPENBLAS_NUM_THREADS=1
for id in T1-02 T1-04 T1-06; do
  for size in small full; do
    Rscript --vanilla analysis/03_tier1/pilot.R "$id" "$size"
  done
done
```
