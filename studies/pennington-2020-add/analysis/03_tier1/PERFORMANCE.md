# Synthetic pilot before the full run

On openclaw (4 cores, 15.5 GiB), I ran the following from the study root under the pinned R runtime.

```sh
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" OPENBLAS_NUM_THREADS=1 Rscript --vanilla analysis/03_tier1/pilot.R
```

The input was review/step2_synthetic/synthetic_small.rds (40 retained participants). Times are elapsed seconds per unit. Peak RSS is the cumulative Linux VmHWM in KiB for the parent. For the forked phase, budgeting a full parent footprint per worker as well gives about 605 MiB on the pilot. There is no model compilation. Names of alternative MM routes below refer only to synthetic timing exercises. The study run evaluates those routes only after a completed fit fails its gate.

| Unit | Compile | Sample | Post-process | JSON write | Peak RSS |
|---|---:|---:|---:|---:|---:|
| MM default, F2 | 0 | .00667 | .000010 | .00042 | 84200 |
| MM KS2014 | 0 | .01977 | .000011 | .00075 | 84288 |
| MM extended, F1 | 0 | .05082 | .000009 | .00066 | 84288 |
| 250 splits, scalar | 0 | 2.977 | .187 | .00033 | 106968 |
| 30 participant draws of 200 splits, serial | 0 | 3.073 | .0043 | .00044 | 124284 |
| 250 splits, batched | 0 | .331 | .025 | .00035 | 154896 |
| 30 participant draws of 200 splits, three workers | 0 | .323 | .0026 | .02322 | 154896 |

MM times average ten replicates. Scaling by 99/40 projects about .05 s for the primary and .20 s for all routes combined. No MM changes were needed. For reliability, scaling by participants and outer iterations projects 157 + 507 s with scalar code versus 18 + 54 s with batching and three workers. The 20,000-split rule would increase the latter total to about 125 s. These estimates exclude shared data loading and package startup. The cached eight double matrices need about 30 MiB at 5,000 splits, 121 MiB at 20,000. Column temporaries and copies also fit within the host budget.

Each split orders independent uniform keys and uses a separate coin for an odd extra observation. Ordering in batches and summing by column replaced separate calls to order and mean. The cached half means are independent of participant resampling. I vectorised the per-column replacement and Pearson correlation, retaining the replacement step inside every resample. The parent generates all participant and split indices under the locked bootstrap seed before distributing deterministic work. Against scalar order, mean, replacement, and cor with serial resampling on identical random draws, the maximum absolute differences were 8.88e-16 in half means, 7.77e-16 in corrected coefficients, and 5.55e-16 across all bootstrap statistics including alpha. The pilot asserts agreement within 1e-12. No counts, thresholds, gate, or model settings changed.

## Additional shared-order diagnostic

Before running T2-05 on study data, I ran analysis/04_tier2/pilot.R with the same prefix and synthetic input. No compilation was needed. For 250 splits and ten bootstrap draws of 200 splits, the scalar implementation took 2.475 s to form the halves, .469 s for point estimates, 3.845 s for resampling, .003 s for intervals, and .013 s to write, with parent peak RSS 80,320 KiB. Batched splits, vectorised replacement and correlation, and three deterministic workers took .304, .020, .104, .009, and .016 s respectively (126,268 KiB parent peak). Subtracting order means by column gives the same residuals as regressing each half on the order factor. The maximum absolute discrepancy in the medians and differences across the pilot and its replicates was 4.44e-16. Scaling by participant and replicate counts projects about 67 s on openclaw (about 2,050 s for the serial reference). Both estimates include rebuilding the half bank from seed so Tier 2 can run independently of the Tier 1 process. Both arms share it in memory.
