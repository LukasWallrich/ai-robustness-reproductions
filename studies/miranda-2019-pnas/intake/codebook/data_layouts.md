# Input codebook

This codebook records fields and units. The original workbooks and source metadata are indexed in `../inventory.json`.

## PNAS attachments

- S1A columns are the Palmer stem-cell list, the Ben-Porath proliferation list, and the curated TCGA-annotated stemness signature. Each nonempty entry is a human gene symbol. Each column is an independent list, so physically aligned rows carry no paired meaning.
- S1B lists comparison gene sets in separate columns. S2 contains one cancer-testis antigen gene symbol per populated row.
- The appendix Key Resources Table lists inputs, source publications and software. Figure captions give the endpoints, units and cohort eligibility rules used for the published displays.

## TCGA and Pan-Cancer Atlas

- Xena GDC STAR FPKM-UQ uses Ensembl gene identifiers on rows and TCGA sample-vial barcodes on columns, with continuous upper-quartile normalized expression on the log2(FPKM-UQ + 1) scale. Sample code comes from the barcode sample segment. The participant identifier is the first three barcode segments.
- The Liu clinical workbook has one row per participant in its clinical table. The workbook explanations document clinical categories and endpoint codes. OS, DSS, DFI and PFI have a binary event indicator and a time in days. The TCGA project field records the cancer cohort.
- The Aran purity table has sample barcodes and fraction-scale estimates from ESTIMATE, ABSOLUTE, LUMP, pathology and their consensus. Its consensus field governs the paper's purity eligibility filter.
- The Malta stemness table records specimen-keyed indices. mRNAsi is a continuous dimensionless index bounded by zero and one.
- PanImmune Table S1 uses a participant barcode and records cancer metadata, immune subtype, estimated proportions, ITH and predicted antigen burdens. CIBERSORT is a separate relative immune-cell fraction table with TCGA barcodes and continuous fractions for cell populations.
- Andor Figure 2 source data include participant-keyed EXPANDS and PyClone counts and long tables of inferred clone sizes. Figure 5 and Table 1 source files provide counts with survival duration in days and censoring status. Table 1 labels its clone count as purity-normalised.
- Rooney Table S5B records continuous locus-specific expression in reads per million (RPM), keyed by the TCGA RNA specimen barcode where available. Tables S5A and S5C are published summary outputs.
- Firehose mutation-rate tables use TCGA tumor barcodes. Counts are variants, coverage supplies the effective coverage denominator, and rate_non is the nonsynonymous rate per covered base. The separate PanImmune mutation-load table reports rates per megabase.

## Other expression cohorts

- GEO series matrices label samples with GSM identifiers and probes with platform feature IDs. GEO `!Series` and `!Sample` metadata lines define design, processing, platforms and sample descriptors. GSE81089 has a separate gene-by-sample Cufflinks FPKM matrix. Tissue and sample codes map through its GEO metadata.
- GSE30652, GSE15192, GSE31257 and GSE76009 validate the signature on distinct sources, including cell types, sorted fractions and donor- or specimen-level replicates. A GEO sample is not automatically an independent participant.
- The E-MTAB-6149 IDF describes the experiment and SDRF records the sample, library and assay structure. The ArrayExpress CellView workspace is processed Lambrechts data, with cell-level expression and accompanying embedded metadata. Exact cohort labels and anonymized patient-code mappings used by Miranda require separate provenance.
- CCLE GCT is a feature-by-cell-line expression matrix. The associated annotations describe cell-line identifier and tissue. A cell line is the observational unit for the paper's CCLE figures.

## Deposited endpoint definitions

The Liu TCGA-CDR workbook includes two value-free notes sheets. The exports preserve the text and column layout, with surrounding whitespace trimmed. [TCGA-CDR notes](Liu-TCGA-CDR_Notes.tsv) · [Additional endpoint notes](Liu-ExtraEndpoints_Notes.tsv)
