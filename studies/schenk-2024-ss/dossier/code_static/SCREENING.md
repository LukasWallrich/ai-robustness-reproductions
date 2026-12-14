# Static code screening

The sole published R script is reproduced here with the edits below. Line numbers refer to the source under `data/raw/upstream/code/`. The file is supplied for static review. Original code and all deposited artefacts remain in the ignored upstream tree.

| Original lines or release path | Treatment |
| --- | --- |
| R script 32–55, 63, 75–76, 78–82, 84–95 | Removed standalone distribution, missingness, imputation inspection and diagnostic print or plot calls. Kept the imputation settings and transformations. |
| R script 192, 197, 201, 203, 212, 216, 218, 226, 230, 232, 239, 243, 252, 257, 266, 271, 568 | Removed standalone print expressions for model and contrast objects, plot display and AIC labels. Kept the calculations and plot specification. |
| R script 198, 258, 272 | Assigned AIC computations to named objects to suppress console output. |
| R script 193, 213, 227, 240, 253, 267, 300, 309, 318, 326, 338, 347, 356, 365, 404–405, 413, 421–422 | Suppressed printing from output helper calls with `invisible()` while retaining the computation and its side effects. |
| `.Rproj.user/` | Omitted IDE state and cached source. The cached `7FE015F2-contents` is text-identical to the published script after newline normalisation. |
| `results/allmodels_tab1.csv`, `results/allmodels_tabA1.csv` | Omitted saved coefficient tables. |
| `results/coefficientplot_fig2.pdf`, `results/coefficientplot_fig2.png` | Omitted rendered coefficient plots. |

The script contained no embedded numerical findings. Numeric literals retained in the script specify recodes, seeds, imputation and formatting settings, or figure layout. The release contains no separate log files, executed notebooks or saved fitted models. The supplied `mids` object is imputed analysis data.
