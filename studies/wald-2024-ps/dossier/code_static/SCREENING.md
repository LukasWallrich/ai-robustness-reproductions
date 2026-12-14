# Static screening of the original code

The OSF project exposes one storage provider with two study folders, each with a `data` subfolder. The recursive listing returned 17 files. It contains two R Markdown analysis notebooks and one Stata script. The paper’s publisher supplement is a PDF with historical source links and additional analyses. The linked AsPredicted material is represented by the preregistration PDF, also deposited in Study 2. The project listing had no child component, wiki, standalone codebook, archive, or separate package lock. The Study 2 notebook links the GitHub helper `michaelkardas/bwrappers`. The analysis environment pins that dependency separately. [OSF project](https://osf.io/w8e35/), [publisher supplement](https://journals.sagepub.com/doi/suppl/10.1177/09567976241266778), [preregistration](https://aspredicted.org/ii5dk.pdf).

| Source | Screening action |
| --- | --- |
| `Study 1/study1_code.Rmd`, lines 979, 986–987 | Removed the recorded row and duplicate counts from comments. |
| `Study 1/study1_code.Rmd`, line 1038 | Removed the result-bearing parenthetical from the comment defining the descriptive query. |
| `Study 1/study1_code.Rmd`, lines 1575–1605 | Removed the six pasted Stata probability and confidence-limit vectors for Figure 3 and their labels. Kept the input grid and plotting instructions for inspection. Obtaining Figure 3 values requires a fresh calculation from the original Stata specification. |
| `Study 1/study1_marginsplot_stata_code.do` | Copied byte for byte. Contains model and margins commands with a prediction grid. |
| `Study 2/study2_code.Rmd` | Copied byte for byte. Computation and reporting commands have no embedded output or literal fitted results. |
| `Study 1/study1_code_output.html` and `Study 2/study2_code_output.html` | Excluded both rendered notebooks, which contain printed results and figures. |
| `Study 1/stata_output_study1_marginsplot.docx` | Excluded the Word export of Stata results. |
| All other upstream files | Excluded data, survey materials, preregistration, and the Study 2 redaction note from the code packet. The release contained no standalone analysis logs or saved model objects. |

Line numbers refer to the upstream notebook and are preserved in the screened copy. Computational expressions, plotting parameters and output commands remain for static review. The untouched release is in `data/raw/upstream/`.
