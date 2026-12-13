# Static code screening

Paths and line numbers below refer to `data/raw/upstream/`. The three R analysis
and plotting scripts, the five experiment scripts with embedded JavaScript, the
consent page, and the PHP source are represented here. `Code/helper.R` and the
`Experiment/` source files are byte-identical to the release. Keep these copies
for inspection and use the unedited release for the anchor.

| Source | Removed source lines | Content |
| --- | --- | --- |
| `Code/statistical_analysis.R` | 41, 63, 75, 90, 117, 144, 167, 190, 195, 200, 224, 241 | Standalone posterior and fitted-model summary calls |
| `Code/statistical_analysis.R` | 208–209 | Standalone calculation that prints the percentage below a threshold and its now-orphaned comment |
| `Code/plot_figures.R` | 18–20, 41–43, 50–52, 125–127, 168–171, 203–205 | The PDF device calls and plot display expressions for Figures 3, 2, 4, 5, 6, and S1, respectively |

The release had no logs, notebook outputs, saved fits, or hard-coded empirical
results in source. Numerical design settings, seeds, model constants, graph
reference lines, and estimation code were retained.

The three CSVs under `Data/`, the three task images under
`Experiment/img_bingo50/`, and the project wiki/README are available in the
inventoried release. The static code copy omits the six rendered files
`Figures/fig2.pdf`, `Figures/fig3.pdf`, `Figures/fig4.pdf`,
`Figures/fig5.pdf`, `Figures/fig6.pdf`, and `Figures/supplement.pdf`.
