# Static source screening

The OSF release contains three analysis sources. The screened copies preserve specifications and data transformations for static inspection. Line numbers refer to the original files in `data/raw/upstream/Analysis/`.

| Source | Removals |
| --- | --- |
| `230412 CR.do` | Lines 7, 104, 109, 112, and 277–279. Removed inline comments recording imported row totals, derived file dimensions, participant and rating counts, and screening and completion counts. Kept commands that calculate these quantities and the country-index recode inputs at lines 73–86. |
| `bootstrap_fns.R` | Lines 110–111, 114–115 and 123–124. Removed active progress printing and commented-out progress print calls. Kept helper functions, seeds and resampling settings. |
| `CovidCountryAUC.Rmd` | Lines 87–108. Removed the two display-only sections that print formatted, rounded AUC tables for selected crowd sizes. Kept calculation and plotting specifications. |

No deposited log, embedded notebook output, rendered analysis document, saved model or cached results file appears in the upstream listing. The R Markdown YAML declares output formats and the sources contain commands to create files when run. Those are source instructions. The three screened copies were inspected without executing them.
