# Final accuracy gate for 6B → 6C

## Abstract read in isolation

Xiang and colleagues compared how people estimated the chance of the next bingo colour with how other people picked a colour. At 60/40 odds, averaging across colours reveals that people underestimated repetition even in probability reports, with a larger bias in choices. At even odds the evidence leaves room for a bias in reports. Sampling from reports still failed to recover the choices in the comparisons that could be checked. Separate groups without random assignment or verifiable response quality leave the source of the bias unresolved.

The 213-word abstract meets §1.2. It explains the original inference, the reason for averaging, the size of the two effects relative to the true rate, and the limits imposed by the available data. It restricts the sampling result to verified settings.

## One correction required

**Owner 6C · Ledger #4 · manuscript/manuscript.qmd line 99, §4.3 ¶2, PDF p. 5.** “The authors’ own Bayesian two-sample t test gives only anecdotal evidence for a mean difference of −1.12 percentage points (Table 2).” This reverses the direction of evidence. The sample difference is −1.12 points, but BF₁₀ = 0.56 weakly favours equal means (Table 2 and its key, Supplement C, `results/tier1/T1-04.json`, `cells.exp3_vs_exp1a.alternative`). Preserve the inline mean binding and separate the estimate from the test. Suggested wording for the rendered sentence is “The observed mean difference was −1.12 percentage points, but the authors’ Bayesian two-sample t test weakly favours equal means (Table 2).” The following conclusion that sensitivity remains unresolved is correct.

## Remaining checks

Compared `6bd2b52` with `e526ac5` and checked the ledger and verification table against the rendered text, exhibits, Supplement A–F and saved verdicts.

| Ledger | Findings |
|---|---|
| #1–2 | §4.1, Figure 1, Table 2 and Supplement C distinguish participant means from pseudomedians. Reversal, minority-colour calibration, weak evidence for compression and the qualified maximising account retain their meanings. Both choice effects survive. |
| #3 | §§2, 4.2 and 5 retain the informed-prior uncertainty, slider limitation and missing quality records. |
| #4, #7 | Apart from the sentence above, §4.3 preserves the small Experiment 3 mean shift, smaller sample median and cohort confounding. Table 2 and Supplement C distinguish streak reweighting, the imprecise regression on 46 shared sequences and the between-cohort trial-order interaction. |
| #5 | §4.4, Figure 2 and Tables S10–S11 preserve the authors’ visual checks, the corrected 50% limit and the 11 verified mismatches. Experiment 2 at k = 5 retains the moderate 60% result and failed 40% check. The full-grid and decision-stage claims remain unresolved. |
| #6 | §§2–3, Table 1, Statements and Supplement A–B and E–F retain the unmodified rerun, 88/88 computable matches, missing logs, critique provenance, review access, exploratory separation and pending human sign-off. |
| #8 | §§4.1, 4.4–4.5 and Supplement C–D retain the sparse, breakpoint-sensitive Bayesian upper slope, sample losses, distinct Wilcoxon and Bayesian results, weaker Experiment 3 evidence and both exploratory qualifications. |

The prose audit has zero hard failures. All 23 tables have captions. The changed helpers and inline expressions preserve the reported values and units. No other binding, syntax or interpretation error surfaced.

I inspected the changed pages in the main PDF (1–8) and Supplement (S9–S10, S18, S20–S34). Their text and positions match the combined PDF. No clipping, overlap or broken typography was visible. Temporary rasters were removed.

GATE: MICRO-FIX (1 items)
