# Release rights

The public OSF project and its preservation registration select **CC0 1.0
Universal**. This permits reuse and redistribution of the authors' deposited
data, code, task materials, and figures to the extent they hold the relevant
rights. CC0 §4 preserves any third-party rights. The README identifies
`RH2023_study2A.csv` as retrieved from a separate Rao and Hastie OSF project.
The copy is publicly downloadable from the Xiang release and usable for the
local reproduction. The README links to the original participant-predictions
workbook. The source OSF project has no licence in its project metadata, so a
redistribution bundle should point to the deposited copy and credit Rao and
Hastie. The journal article under `intake/` carries a separate publisher reuse
notice on p. 451. The OSF licence covers the deposited
files. [OSF project metadata](https://api.osf.io/v2/nodes/67nsd/),
[registration metadata](https://api.osf.io/v2/registrations/vru6y/),
[CC0 legal code](https://creativecommons.org/publicdomain/zero/1.0/legalcode),
[OSF README](https://api.osf.io/v2/wikis/udkyw/content/),
[Rao and Hastie source project metadata](https://api.osf.io/v2/nodes/2d93t/)

## Scope & availability boundary

The Research Transparency Statement on pp. 452–453 says that “All primary
data are publicly available” and “All analysis scripts are publicly available”
for Experiments 1a–3. The OSF README lists three CSVs. It assigns
`IID_dat.csv` to Experiments 1a, 1b, 2a and 2b, and
`RH_replication_dat.csv` to Experiment 3. It identifies
`RH2023_study2A.csv` as third-party data. It says `statistical_analysis.R`
“contains all the statistical tests reported in the manuscript” and lists
`plot_figures.R` and `helper.R` for the figures. The HTML tasks describe
elicitation and stimulus generation. The README records jsPsych 7.3.4, which
the HTML loads from a separate runtime directory. [OSF README](https://api.osf.io/v2/wikis/udkyw/content/)

| Paper component | Released input and computability |
| --- | --- |
| IID probability judgements and point predictions (abstract, pp. 451–452, Results pp. 454–460, Figs. 2, 4 and 5) | `IID_dat.csv` contains trial responses, participant clusters, response formats, sequences and objective benchmarks. It supports recomputing the departures from the benchmark at 50%, 40% and 60%, the point-prediction comparison, and the extent to which effects vary across the tested contexts. |
| Reconstruction of point predictions from probability judgements (abstract, pp. 454, 458–460, Fig. 5 and Fig. S1) | The two IID response formats, trial covariates, sampling and thresholding code, and seed are released. The tested transformations and comparisons can be recomputed. The response formats belong to different experiments and participants, so the claim about an individual decision mechanism is an interpretation beyond what the released observations identify directly. |
| Table 1, both blocks (p. 458) | Experiment 1b uses `IID_dat.csv` and Experiment 3 uses `RH_replication_dat.csv`. The released R code specifies both mixed-effects fits. The coefficient estimates, posterior SDs and credible intervals are computable, subject to the pinned backend and sampling variability. This is the only numbered table in the article. |
| Filtered sequences and the Experiment 3 comparison with Experiment 1a (pp. 460–461, Fig. 6) | Both Xiang trial files and the Experiment 3 stimulus code are present. The comparison, design distributions and participant summaries are computable. |
| Rao and Hastie Study 2A reanalysis (p. 454, Fig. 3 on p. 456) | `RH2023_study2A.csv` contains the bingo50 observations used by the released R code alongside the analyst and stock scenarios. The Figure 3 analysis is computable. The separate Rao and Hastie unknown-rate findings cited on p. 462 require other source data. |
| Final samples and trial counts (pp. 451–453, 459–460) | Completed released participant and trial counts are computable. On p. 453 the compensation sentence says “eight trials” while the procedure on the same page says 18. The CSVs support checking completed counts and the scripts describe the task. The recruitment and payment records are unavailable. |
| Recruitment, exclusions, pilots and cited external records | The paper describes the comprehension check and no exclusions of enrolled participants or observations (p. 453). The public CSVs lack recruitment, enrolment, comprehension-check, timing, demographic, and payment records. Experiment HTML scripts capture some of these fields. The release contains no pilot data, no Asparouhova et al. trial records for the secondary summary on p. 452, and no Rao and Hastie unknown-rate data for the discussion on p. 462. These claims and counts lack source records in this release. |

The paper lists no restricted or exempted primary analysis dataset. The
availability limits above concern source records absent from the public
deposit. The three analysis CSVs total about 0.8 MB, and the complete release
with the working CSV copies is about 2 MB. The working and upstream locations
are under `data/raw/`. `intake/inventory.json` records original download
URLs, byte sizes, and SHA-256 digests. The project wiki is preserved verbatim
as `data/raw/upstream/README.md`. All 22 OSF storage files match the registered
archive by path and SHA-256. [OSF registered file archive](https://doi.org/10.17605/OSF.IO/VRU6Y)
