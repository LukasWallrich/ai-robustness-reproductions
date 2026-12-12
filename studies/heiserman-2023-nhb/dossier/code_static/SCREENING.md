# Static code screening

`replication code.do` is the only executable script in OSF storage. The screened copy is byte-identical to release version 1. It contains Stata analysis commands, variable names, table and figure references, and model constants. It contains no logs, saved fits, printed output, or hard-coded estimates. No script lines or released scripts were removed.

The publisher's Excel workbook contains formulas alongside study-specific numerical inputs and cached results. It is an external source artifact kept at `data/raw/upstream/41562_2023_1703_MOESM4_ESM.xlsx` and omitted from this dossier. The two Stata datasets and article and supplement PDFs are also outside the static code dossier. No notebook, rendered document, saved model, or Stata log was present in the OSF release.
