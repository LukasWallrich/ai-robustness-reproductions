# Native reproduction

## Execution and patches

No upstream lines changed. The first run executed `statistical_analysis.R`
and `plot_figures.R` in separate R 4.5.3 processes with the library pinned
by `env/renv.lock`. A temporary directory exposed the three upstream R files
under `Code/` and linked `Data/` to `data/raw/`. Figures went to the
temporary `Figures/` directory. This preserved the scripts' relative paths.
The complete combined output is in `first.log`.

From the study root, run `analysis/01_anchor/run.sh` to repeat both scripts
and write `results/repro_anchor.json` and `analysis/01_anchor/run.log`.
The wrapper captures warnings and exports existing R objects. It counts
participants from the released trial rows, and exports the Experiment 3
percentage before the original script rounds it for display. Method counts
that explicitly describe recruitment have cause code `external_record`
because the release contains completed trial records and omits recruitment
logs. The corresponding released counts appear alongside those rows.

The Bayes factors use BayesFactor's deterministic integration. The JSON
records its relative integration error separately from MCSE. The `delta`
rows use the script's posterior quantiles and quantile-specific MCSEs from
the original single chain. R-hat is based on splitting that chain. The
threshold model's MCSEs are conditional on the realised tie draw. Repeating
tie randomisation would introduce a separate source of variation.

## Substantive code-correctness assessment

### Runtime and dependencies

The public release has no session record. The anchor uses the study's
historical package lock and native RStan backend documented in
`env/ENVIRONMENT.md`. The R 4.5.3 lock takes precedence over the host R
version recorded in `state/pipeline.json`.

### Third-party software

No third-party software defect was established. The first statistical and
plotting runs both exited successfully. The rank tests use native R's defaults
for reference distributions and continuity correction. The exporter also
records sampler diagnostics from both RStan fits.

### Original implementation

- The Xiang analyses use the released trial rows, filter by response format
  and base rate where specified, and average `repetition` within participant
  and base rate. The scripts apply no further participant or trial exclusions
  to these records. The released CSVs omit the comprehension-check records
  and the original Xiang response fields, so exclusions before release and
  row-by-row Xiang reverse-coding cannot be verified. The task code
  complements probability judgements on blue-terminal trials and scores
  a matching point prediction as 1. The released point outcomes use 0 and
  100. In the Xiang CSVs, all recorded streak lengths agree with the released
  sequences. Every Experiment 2 participant has one 40% terminal colour
  and one 60% terminal colour in the trial records. For the Rao–Hastie bingo
  rows, recomputing the orientation from `prediction_raw` and the terminal
  colour agreed with all 1,008 supplied recodes. The Rao–Hastie Lilliefors
  test uses trial rows. Figure 3 plots participant means
  (`statistical_analysis.R` 9–15, `helper.R` 1–9).
- The one-sample Wilcoxon calls use the stated benchmarks and the two-sample
  call compares the two independent experiment groups. The script always
  derives a non-positive Z from the two-sided p-value, which cannot identify
  the direction of the effect. The signed-rank test's location interpretation
  also requires symmetry, while the paper describes it as a test of the median.
- The thresholding code applies the stated ground-truth cutoffs and draws ties
  using the objective probabilities. Its interpretation in the paper as
  infinitely many Bernoulli samples differs from the implemented sampling
  rule in the 40% and 60% conditions. The limit of the sampling rule switches
  at 50%. The anchor retains the ground-truth cutoff and the single tie draw
  from the shared seeded stream (`statistical_analysis.R` 77–89 and 192–199,
  `plot_figures.R` 96–114).
- The two mixed models use participant-by-streak means with an intercept,
  linear streak term, and quadratic streak term, each with a participant-level
  random effect. These match the stated model structure
  (`statistical_analysis.R` 66–74 and 233–240).
