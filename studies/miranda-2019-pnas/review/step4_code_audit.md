# Step 4B Code, Result and Concordance Audit — `miranda-2019-pnas`

## Defects

None. Zero blocking or material defects were found across the lock integrity checks, Axis A reconstructions (`anchor_mode: "methods_recode"`), Tier 1 scripts and JSON outputs (`T1-01`–`T1-08`), Tier 2 concordance diagnostics (`T2-01`–`T2-04`), concordance attribution (`analysis/04_tier2/concordance_causes.yaml`), figures (`site-associations.png`, `erv-slopes.png`), or performance pilot (`analysis/03_tier1/PERFORMANCE.md`).

Two minor non-defect formatting observations (no effect on any estimate, gate, contract validation, or verdict):
1. `protocol/tier1_plan.md` line 151 described Fig. 4 row-flow outputs as having measure, analytic level, and site in the first three columns; `results/tier1/T1-02.json` and `results/tier1/T1-03.json` instead encode measure (`expands`, `thorsson`, `pyclone`) and analytic level (`source`, `expression`, `patient_sites`, `median_sites`, `patient_membership`) as structured JSON nesting keys with `site` as the first field in each table. All required reconciliation counts and membership lists are present and complete.
2. In `analysis/03_tier1/common.R` (`link()`), the expression-side flow table counts `unmatched = sum(!person %in% joined$person)` and `ambiguous = sum(person %in% src[ambiguous == TRUE, person])`, which would double-count an ambiguous participant in both columns if any existed. Verified `ambiguous == 0` in every linked table (`T1-02`, `T1-03`, `T1-04`, `T1-05`), so zero counts are affected.

---

## 1. Lock Integrity, Provenance, and Ticket Timing

- **Lock receipt verification:** All 16 locked study files and all 5 locked rubric/script standards in [protocol/lock_receipt.json](/home/lukas/.t3/worktrees/ai-repro-trial/study-miranda-2019-pnas-bba576422e58365a/studies/miranda-2019-pnas/protocol/lock_receipt.json) (locked `2026-12-16T13:33:41Z`, commit `238c150e`) match their current SHA-256 digests identically.
- **Tier 1 SHA-256 & schema contract:** `verdict_engine.py check-results --study .` exited `0` (`Valid: T1-01, T1-02, T1-03, T1-04, T1-05, T1-06, T1-07, T1-08`). All 8 JSON files record `execution_status: "complete"`, exact `checks_sha256: "177c4f65c542f369167965f8540eccc3a7243f3a82d5dfbaaa1ebd0f0b7c2e95"`, `route: "primary"`, `evidence_status: "eligible"`, and `gate: {"pass": true}`. No computed numbers are embedded inside prose/text strings in `results/tier1/*.json` or `results/tier2/*.json`.
- **Tier 2 ticket registration order:** [protocol/tier2_tickets.md](/home/lukas/.t3/worktrees/ai-repro-trial/study-miranda-2019-pnas-bba576422e58365a/studies/miranda-2019-pnas/protocol/tier2_tickets.md) was committed at `2026-12-16 17:09:22 +0000` (`0ef13af1`), prior to the Step 4A execution commit (`75ff500b`, `2026-12-16 17:21:20 +0000`) containing `analysis/04_tier2/` and `results/tier2/T2-01.json`–`T2-04.json`.
- **Post-lock external candidates (`PX-`):** [protocol/postlock_external_candidates.md](/home/lukas/.t3/worktrees/ai-repro-trial/study-miranda-2019-pnas-bba576422e58365a/studies/miranda-2019-pnas/protocol/postlock_external_candidates.md) routed zero `PX-` candidates; none entered Tier 1 or Tier 2.

---

## 2. Axis A Reproduction Audit (`anchor_mode == "methods_recode"`)

- **Methods fidelity without tuning:** Because Miranda et al. (2019) released no analysis scripts (`anchor_mode: "methods_recode"`, `original_lang: "none"`), [analysis/01_anchor/anchor.R](/home/lukas/.t3/worktrees/ai-repro-trial/study-miranda-2019-pnas-bba576422e58365a/studies/miranda-2019-pnas/analysis/01_anchor/anchor.R) and [analysis/02_recode/](/home/lukas/.t3/worktrees/ai-repro-trial/study-miranda-2019-pnas-bba576422e58365a/studies/miranda-2019-pnas/analysis/02_recode/) provide two independent clean-room Methods reconstructions. Neither reads `intake/original_values.yaml` or tunes sample/feature choices to printed figures (e.g., `anchor.R` uses GENCODE v36 mapping 103/109 stemness genes, primary-only CRC `n = 566`, `T$` lung `n = 197`, Andor Fig. 5 `n = 943`, and CCLE ERV `median > 0` giving 7 expressed ERVs; `02_recode` independently uses GENCODE v22 mapping 109/109 stemness genes, full CRC `n = 585`, metadata-matched lung `n = 199`, Andor Fig. 2 `e,g` `n = 945`, decreasing-mean gene ordering, and CCLE ERV `median > 1` giving 3 expressed ERVs).
- **Restricted-data targets:** All author-provided IHC validation targets (`Fig. 3A–D`, 30 numeric targets in anchor; 31 including `p4_ihc_n_cohorts` in recode) and Lambrechts scRNA-seq per-patient targets (`Fig. 6B`, 14 targets) carry `value: null`, `cause_code: "restricted_data"`, and verbatim citations to Methods p. 9028 and `intake/rights.md`.
- **Concordance totals (`results/concordance.json`):**
  - `paper_vs_anchor`: 92 computable targets — 42 Exact, 7 Minor deviation, 0 Unquantified, 43 Material discrepancy, 0 Not reproducible; 44 `restricted_data` excluded (`reproduction_scope: "partial"`).
  - `paper_vs_recode`: 91 computable targets — 42 Exact, 8 Minor deviation, 0 Unquantified, 41 Material discrepancy, 0 Not reproducible; 45 `restricted_data` excluded.
  - `anchor_vs_recode`: 91 computable targets — 51 Exact, 0 Minor deviation, 40 Material discrepancy, 0 Not reproducible.
  - `unattributed: []` (100% of non-exact comparisons attributed in [analysis/04_tier2/concordance_causes.yaml](/home/lukas/.t3/worktrees/ai-repro-trial/study-miranda-2019-pnas-bba576422e58365a/studies/miranda-2019-pnas/analysis/04_tier2/concordance_causes.yaml)).
- **Verification of causes against evidence (`T2-01`–`T2-04`):**
  - `T2-01` ([results/tier2/T2-01.json](/home/lukas/.t3/worktrees/ai-repro-trial/study-miranda-2019-pnas-bba576422e58365a/studies/miranda-2019-pnas/results/tier2/T2-01.json)): Exchanging only the TCGA score vectors on identical `n = 8,381` specimens reproduces `anchor_vs_recode` exactly for `f1b_panel_surv_across_rho` (`-0.5662` → `-0.4513`), `f1b_cap_surv_across_p` (`0.00746` → `0.04004`), `f1c_panel_hazard_trend_rho` (`-0.5558` → `-0.4805`), `f1c_cap_hazard_trend_p` (`0.00997` → `0.02889`), `p4_across_immune_p` (`0.8633` → `0.7669`), and `p4_purity_stemness_p` (`0.7565` → `0.7422`). Crossing score exchange with age removal/missing-age inclusion reproduces `p2_pancancer_cox_loghr` (`0.2338`, `n = 8,314` → `0.2283`, `n = 8,334`). Contributions of GENCODE version vs feature order inside those score vectors are appropriately marked unresolved.
  - `T2-02` ([results/tier2/T2-02.json](/home/lukas/.t3/worktrees/ai-repro-trial/study-miranda-2019-pnas-bba576422e58365a/studies/miranda-2019-pnas/results/tier2/T2-02.json)): Confirms `p4_crc_full_n` (`585` vs `566` primary-only; attenuating `ρ` from `-0.0896` to `-0.0157` on frozen scores) and `p4_lung_rnaseq_n` (`197` vs `199` adding `L608T_2122`, `L771T_1`; `ρ` shifts from `-0.1123` to `-0.1134`). Remaining `paper_vs_*` and `anchor_vs_recode` correlation gaps are properly left unresolved in part.
  - `T2-03` ([results/tier2/T2-03.json](/home/lukas/.t3/worktrees/ai-repro-trial/study-miranda-2019-pnas-bba576422e58365a/studies/miranda-2019-pnas/results/tier2/T2-03.json)): Reordering identical CCLE gene rows from source order to decreasing mean abundance reproduces `anchor_vs_recode` exactly for `p6_ccle_ifn_rho` (`-0.3602` → `-0.3667`), `p6_ccle_ifn_tissue_p` (`3.97e-6` → `6.89e-8`), `p6_ccle_ifn_nonheme_p` (`0.001175` → `3.73e-5`), `s10_ervk3_1_p_unadjusted` (`0.001257` → `0.000241`), and `s10_ervk3_1_p_tissue` (`0.9106` → `0.8028`). Switching median RPKM threshold `0` → `1` reproduces `p6_ccle_erv_n_expressed` (`7` → `3`) and `p6_ccle_erv_n_neg_sig` (`6` → `3`, both retaining `2` after tissue adjustment).
  - `T2-04` ([results/tier2/T2-04.json](/home/lukas/.t3/worktrees/ai-repro-trial/study-miranda-2019-pnas-bba576422e58365a/studies/miranda-2019-pnas/results/tier2/T2-04.json)): Switching Andor Fig. 5 (`MOESM12`, `n = 943`) to Fig. 2 (`MOESM9`, `n = 945`, adding `TCGA-63-7021` and `TCGA-63-7023`, 0 disagreements on 943 shared patients) plus exchanging scores reproduces `f4b_cap_n`, `f4b_cap_p` (`0.00730` → `0.00648` → `0.00604`), and `f4b_panel_rho` (`0.2785` → `0.2799` → `0.2761`).

---

## 3. Tier 1 Code Audit Against Locked Plan

Every script in [analysis/03_tier1/](/home/lukas/.t3/worktrees/ai-repro-trial/study-miranda-2019-pnas-bba576422e58365a/studies/miranda-2019-pnas/analysis/03_tier1/) was checked line-by-line against [protocol/tier1_plan.md](/home/lukas/.t3/worktrees/ai-repro-trial/study-miranda-2019-pnas-bba576422e58365a/studies/miranda-2019-pnas/protocol/tier1_plan.md) and [protocol/checks.json](/home/lukas/.t3/worktrees/ai-repro-trial/study-miranda-2019-pnas-bba576422e58365a/studies/miranda-2019-pnas/protocol/checks.json):

| Check | Script | Locked Specs Verified (Samples, Signs, Contrasts, Defaults, Seeds, Gates) |
|---|---|---|
| Shared TCGA | `inputs.R`, `tcga.R` | `LC_COLLATE = "C"`, 21 Fig. 1A projects in alphabetical order, exact GENCODE v36 mapping, highest linear prefilter FPKM-UQ mean with byte-order ID tie-break preserving ACC source row order (`59,427` unique symbols; `103/109` stemness genes), code `01` (+ `06` SKCM), duplicate participants dropped prior to Aran CPE `[0,1]` join (`n = 8,381`; 0 cross-site Aran mismatches), serial `GSVA::ssgseaParam(alpha=0.25, minSize=1, maxSize=Inf, normalize=FALSE)`, pooled `xCell::rawEnrichmentAnalysis(..., parallel.sz=1)` summing separately z-scored `CD8+ T-cells`, `NK cells`, `B-cells`. |
| `T1-01` (C1) | `immune.R` | Identical IHC-complete cohort (`n = 8,353`), within-site midranks, OLS residualization on `rank(IHC)` and contextual `rank(CPE)` without reranking, `t` approximation on `n - 2` (marginal) and `n - 3` (partial) df, 21-position BH family, full failed-site lower/upper bounding (0 sites failed). |
| `T1-02` (C2, core) | `ith_inputs.R`, `ith.R` | EXPANDS (`a,c` verified against `e,g`, `n = 945`, 11 sites) and Thorsson (`Intratumor Heterogeneity` in `[0,1]`, `n = 7,524`, 21 sites). Exact locked two-column per-site natural cubic CPE spline with `(min, median, max)` knots (`a < m < b` verified in every site), common `S` slope, ordinary OLS 95% `t` CI, FWL residualization cross-check (`diff <= 2.78e-16`). |
| `T1-03` (C2) | `callers.R` | Verified EXPANDS (`a,c`/`e,g`) and PyClone (`b,d`/`f,h`) companion sheets, exact paired intersection (`n = 888`, 11 sites), site-median Spearman and `Y ~ S + site + CPE` OLS, full-to-paired shifts reported. |
| `T1-04` (C3) | `order.R` | Liu TCGA-CDR complete OS (`OS in {0,1}`, `OS.time >= 0`, `n = 8,334`, 21 sites), same-patient median `S`, unweighted KM curves with first `surv <= 0.5` (0 sites hit exact `0.5`, so identical to `summary(survfit)`), exact integer doubled-rank DP over reached blocks and 6 unreached sites respecting `med <= last_obs`, both witness orders verified (`verified = true`). |
| `T1-05` (C3, core) | `survival.R` | Complete OS + finite positive `age` (`n = 8,314`), 21 per-site Efron Cox models `Surv(days, OS) ~ S + age + CPE` (`iter.max = 20`, `robust = FALSE`, 0 warnings), 95% Wald CIs, `cox.zph(transform = "km")` recorded, 21-test BH adjustment. |
| `T1-06` (C4, core) | `ccle.R` | Unique human Reactome pathway `R-HSA-909733` (`reactome.db 1.96.0`, 58 Entrez → 57 unambiguous symbols via `org.Hs.eg.db 3.23.1`, 1 unresolved `43740575`, 57/57 mapped), CCLE 18Q1 GCT deduplicated by max raw RPKM mean with byte-order ID tie-break, `log2(RPKM + 1)` frozen before filtering, full-GCT `S` and `F` z-scores, `Cell_lines_annotations_20181226.txt` exact `CCLE_ID` crosswalk (985 known `Site_Primary`, 41 literal `NA` missing site, 22 unmatched), `> 10` lines per tissue (`n = 966`, 20 tissues), blood/lymphoid excluded (`n = 797`, 19 tissues), paired `F ~ S` vs `F ~ S + site` OLS. |
| `T1-07` (C4) | `erv_methods.R`, `erv.R` | Rooney S5B `Provenance == "TCGA"`, 66 `^ERV` columns (0 other ERV columns), unambiguous 16-char specimen match (`n = 4,787`), raw type-7 IQR strictly above median (`m = 33`), `Y = log2(1 + RPM)` unscaled, `vegan::rda(Y ~ S + Condition(site + I))` with `scale = FALSE`, locked RNG `Mersenne-Twister`/`Inversion`/`Rejection`, seed `181821L`, 1,000 reduced-model permutations (`permutations.rds` verified exact match), add-one `P`, Clopper-Pearson binomial 95% CI, smoothed MCSE; signed per-locus OLS `y ~ site + I + S` with FWL check (`max error <= 5e-16`), `HC3` SEs, Bonferroni critical value across all `M = 66` screened loci (`qnorm(1 - 0.05/132) = 3.3678`). |
| `T1-08` (C4) | `profiles.R` | Frozen `S` and log-expression in CCLE (`n = 966`, 20 tissues) and TCGA (`n = 8,381`, 21 sites), locked 17-gene heatmap family (16 shared + `BTLA` in CCLE / `CLEC4G` in TCGA), dataset-wide BH preserving full family size (`357` in CCLE with 0 untestable; `374` in TCGA with 1 untestable `READ`/`CLEC4G` constant ranks retained in `n = 374`), all 6 focal cells (`CD276`, `PVR`, `TGFB1` × 2 datasets) reported with full within-group profiles. |

- **Performance equivalence (`analysis/03_tier1/PERFORMANCE.md`):** Verified that `T1-07` is the sole stochastic check, piloted at `n = 500` and `n = 4,787` (`100` permutations) using the exact production functions (`prepare`, `permutations`, `signed`), projecting ~10.1 s and `< 1 GiB` for 1,000 permutations. Zero performance rewrites, approximations, or RNG stream splits were introduced; all locked settings ran unmodified.

---

## 4. Independent Rerun Verification Across All Four Claims

An independent read-only R script executed directly from raw staged files (using `tcga.rds` for frozen TCGA `S`/`I`/`CPE`/`IHC`, and recomputing CCLE `S`/`F` from scratch from raw GCT + annotation + Bioconductor databases) reproduced every core check and key separate check to machine precision:

| Claim | Check / Cell | Saved Estimate / Count | Independent Rerun | Max Abs. Diff |
|---|---|---|---|---|
| **C1** | `T1-01` (`ihc_partial`, `n = 8,353`) | before `18` neg / `11` BH; IHC `18` neg / `12` BH; CPE `20` neg / `12` BH | identical counts across all 21 sites | `4.86e-16` (across all 63 `r` values) |
| **C2** | `T1-02` (`expands_slope`, core, `n = 945`) | anc `0.29993779`, alt `0.28433215`, CI `[0.064888, 0.503777]` | anc `0.29993779`, alt `0.28433215`, CI `[0.064888, 0.503777]` | `4.44e-16` (anc), `2.22e-16` (alt) |
| **C2** | `T1-02` (`thorsson_slope`, core, `n = 7,524`) | anc `0.02401469`, alt `0.02465657`, CI `[0.020574, 0.028739]` | anc `0.02401469`, alt `0.02465657`, CI `[0.020574, 0.028739]` | `0.00e+00` (anc), `3.12e-17` (alt) |
| **C3** | `T1-05` (core, `n = 8,314`, 21 Cox fits) | nom `10` adv / `0` prot; BH `10` adv / `0` prot | nom `10` adv / `0` prot; BH `10` adv / `0` prot | `1.78e-15` (across all 21 `log_hr` & `q`) |
| **C3** | `T1-04` (`median_order_bounds`, `n = 8,334`) | anc `-0.589858`, lower `-0.653247`, upper `-0.512987` (`P = 0.01740`) | anc `-0.589858`, lower `-0.653247`, upper `-0.512987` (`P = 0.01740`) | `3.33e-16` (0 exact-`0.5` KM hits) |
| **C4** | `T1-06` (`ccle_nonheme_tissue`, core, `n = 797`) | anc `-0.21960796`, alt `-0.12374749`, CI `[-0.198126, -0.049369]` | anc `-0.21960796`, alt `-0.12374749`, CI `[-0.198126, -0.049369]` | `4.44e-16` (anc), `1.67e-16` (alt) |
| **C4** | `T1-07` (`erv_negative_breadth`, `n = 4,787`) | `M = 66, m = 33, neg = 32, L = 30, U = 33`; seed `181821` matrix | `M = 66, m = 33, neg = 32, L = 30, U = 33`; exact matrix match | `5.00e-16` (across all 33 slopes) |

---

## 5. Hand-Recomputed Check and Claim Labels

| Leg | Role / Standing / Rule | Saved Evidence vs Locked Criterion | Hand Cell Label(s) | Hand Leg Label |
|---|---|---|---|---|
| `T1-01-C1` | separate / equally_defensible / judgement | IHC-matched anchor `11/21` BH neg (`>= 11`); IHC-partial `12/21` BH neg (`>= 11`); `0` failed sites | `ihc_partial`: `holds` | **`holds`** |
| `T1-02-C2` | **core** / equally_defensible / directional (`+`, `0.5 * anchor`) | `expands_slope`: `lo = 0.0649 > 0`, `b = 0.2843 >= δ = 0.1500`; `thorsson_slope`: `lo = 0.0206 > 0`, `b = 0.0247 >= δ = 0.0120` | `expands_slope`: `holds`; `thorsson_slope`: `holds` | **`holds`** |
| `T1-03-C2` | separate / equally_defensible / judgement | `andor_site_medians`: EXPANDS `ρ = +0.737 (P = 0.0096)` vs PyClone `ρ = +0.313 (P = 0.3486)`; `andor_adjusted_slope`: EXPANDS `β = +0.330 (P = 0.0039)` vs PyClone `β = +0.167 (P = 0.0447)` | `andor_site_medians`: `weakened_uncertain`; `andor_adjusted_slope`: `holds` | **`weakened_uncertain`** |
| `T1-04-C3` | separate / stress_test / judgement | Upper witness `ρ = -0.5130 < 0` with nominal `P = 0.0174 < 0.05` (both witnesses verified) | `median_order_bounds`: `holds` | **`holds`** |
| `T1-05-C3` | **core** / equally_defensible / judgement | `adverse_majority`: `10/21 < 11` BH adverse (nominal anchor also `10/21`); `zero_protective`: `0` BH protective | `adverse_majority`: `weakened_uncertain`; `zero_protective`: `holds` | **`weakened_uncertain`** |
| `T1-06-C4` | **core** / equally_defensible / directional (`-`, `0.5 * |anchor|`) | Oriented `lo = 0.0494 > 0`, `b = 0.1237 >= δ = 0.1098` (56.3% of anchor magnitude) | `ccle_nonheme_tissue`: `holds` | **`holds`** |
| `T1-07-C4` | separate / correction / judgement | `m = 33`, `L = 30 > m/2 = 16.5` (`32/33` negative point slopes, `U = 33`) | `erv_negative_breadth`: `holds` | **`holds`** |
| `T1-08-C4` | separate / equally_defensible / judgement | All 6 pooled `ρ > 0` (`q <= 1.5e-15`), all 6 have mixed within-group signs (`ccle`: 10/10, 14/6, 17/3; `tcga`: 20/1, 18/3, 10/11) | all 6 cells: `indeterminate` | **`indeterminate`** |

**Hand-recomputed focal claim labels:**
- **C1 → `Untested`** (no core leg; `availability: "partial"`).
- **C2 → `Qualified`** (core `T1-02-C2 = holds`, capped by 2 locked `unresolved_threats`; `availability: "open"`).
- **C3 → `Qualified`** (core `T1-05-C3 = weakened_uncertain`, plus 2 locked `unresolved_threats`; `availability: "open"`).
- **C4 → `Qualified`** (core `T1-06-C4 = holds`, capped by 2 locked `unresolved_threats`; `availability: "partial"`).

None of the four claim labels is contested between two readings of the locked rule text.

---

## 6. Figures, Cross-Checks, and Remaining Assumptions

- **Figures verified against JSON results:**
  - [manuscript/figures/site-associations.png](/home/lukas/.t3/worktrees/ai-repro-trial/study-miranda-2019-pnas-bba576422e58365a/studies/miranda-2019-pnas/manuscript/figures/site-associations.png) matches `T1-01.json` (left panel: 21 sites before vs after IHC purity residualization) and `T1-05.json` (right panel: 21 Cox log HRs with 95% Wald CIs, 10/21 filled BH discoveries, 0 protective).
  - [manuscript/figures/erv-slopes.png](/home/lukas/.t3/worktrees/ai-repro-trial/study-miranda-2019-pnas-bba576422e58365a/studies/miranda-2019-pnas/manuscript/figures/erv-slopes.png) matches `T1-07.json` (33 screened ERV loci ordered by slope, 32/33 negative, 30/33 filled with Bonferroni HC3 upper bound `< 0`, 3 open: `ERVH-4`, `ERVS71-1`, `ERVK3-1`, footnote citing 95% HC3 Bonferroni across all 66 screened loci).
- **Cross-checks for shared weaknesses:**
  - `T1-02` FWL vs `lm` and `T1-07` FWL vs `lm` verify numerical solver accuracy given the constructed design matrix, not upstream data linkage or spline/HC3 specification; the independent audit rerun directly rebuilt the inputs from raw workbooks and recomputed the spline basis and HC3 SEs independently.
  - `T1-04` DP objective vs `cor(rank(S), rk)` verifies exact rank optimization conditional on fixed KM curves; it does not capture sampling variability in KM medians.
  - All TCGA checks (`T1-01`–`T1-05`, `T1-07`, `T1-08` TCGA) share the locked modern Xena STAR FPKM-UQ + GENCODE v36 cohort (`n = 8,381`, `103/109` stemness genes). `T2-01` and `T2-04` confirm that substituting the `02_recode` GENCODE v22 scores (`109/109` stemness genes) preserves the `10/21` Cox discovery counts (`T1-05`) and positive Andor adjusted slope (`T1-02`/`T1-03`), while shifting across-cancer rank correlations (`Fig. 1B`, `Fig. 1C`).
- **Assumptions remaining inside each reference model:**
  - **C1 (`T1-01`):** Bulk RNA stemness and xCell raw enrichment scores remain expression proxies without single-cell/spatial separation of malignant cells vs immune infiltration; partial rank residualization on pathology IHC assumes monotone compositional confounding and can absorb true infiltration differences; historical GDC manifests and private Fig. 3 IHC measurements/crosswalks (`n = 33` CRC, `n = 35` lung, `44` ovarian sites / `12` patients) remain unobserved.
  - **C2 (`T1-02`, `T1-03`):** Observed-scale OLS assumes a common linear stemness slope across cancer types and additive Gaussian/homoscedastic errors, does not model the Thorsson zero-mass floor or discrete count dispersion, and leaves across-cancer medians (only 11 Andor sites; unresolved 20 vs 21 Thorsson sites) and true clonal diversity untested.
  - **C3 (`T1-04`, `T1-05`):** Cox models assume proportional hazards (flagged by `cox.zph` in HNSC and pooled fits in `anchor.R` and in 9 sites + pooled in `02_recode`), linear `S`/`age`/`CPE` effects on log hazard, non-informative right censoring, and diagnosis-based time zero without metastatic sampling dates for SKCM; `T1-04` bounds condition on fixed observed KM curves without sampling uncertainty; within-cancer subtype confounding and pooled Cox robustness remain outside the core check.
  - **C4 (`T1-06`, `T1-07`, `T1-08`):** `T1-06` assumes a common linear non-haematopoietic IFN–stemness slope across cultured CCLE tissues (`> 10` lines, known `Site_Primary`) with homoscedastic OLS errors, and cannot test subtype heterogeneity or the unavailable Lambrechts scRNA-seq patient/cell-type crosswalk (`Fig. 6B`); `T1-07` assumes exchangeable residuals under reduced-model permutation, log2(RPM+1) response linearity, large-sample HC3 normality for Bonferroni bounds, and bulk-RNA ERV attribution; `T1-08` measures mRNA rank correlation rather than protein abundance or functional immunosuppression, and its strict uniformity rule routes mixed-sign profiles to `indeterminate`.

AUDIT: PASS
