# Permutation pilot

T1-07 is the only stochastic check. On openclaw (4 cores, 15.5 GiB), I ran
`analysis/03_tier1/pilot.R` separately with arguments 500 and 4787 under the
study's R prefix and single-thread BLAS. The script uses the Step 2 synthetic
TCGA and RPM generators and the production analysis functions. Both runs
used 66 loci and 100 permutations. The larger size uses the baseline
overlap. Each permutation acts jointly on all retained responses, so there
are no separate locus-specific sampling tasks.

| Phase | Small seconds | Peak KiB so far | Large seconds | Peak KiB so far |
|---|---:|---:|---:|---:|
| Compilation (none, installed packages) | 0 | — | 0 | — |
| Load and fit | 0.842 | 206040 | 0.936 | 243652 |
| Generate and test permutations | 0.097 | 224792 | 0.803 | 245624 |
| Signed fits and intervals | 0.212 | 267468 | 0.774 | 251268 |
| Write matrix and results | 0.038 | 267504 | 0.040 | 251268 |

Elapsed time comes from proc.time and process high-water memory from
/proc/self/status. Scaling sampling and conservatively scaling all writes
tenfold gives about 2.4 and 10.1 seconds respectively for 1,000 permutations,
apart from data import and shared scoring. Allowing for additional permutation
storage and copies, the larger job should fit within 1 GiB. No performance
change or stream split was needed. The production run uses the same functions
and the single locked serial stream. The other checks use deterministic
fits or exact enumeration. The timing script is excluded from replay.
