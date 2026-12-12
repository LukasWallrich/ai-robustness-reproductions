# Verdicts: Pooled Discernment Associations and Intervention Effects Hold Under Shared-Headline and Ratio-Variance Corrections, While Country-by-Country and Crowd Threshold Qualifiers Remain Unresolved

**Study:** Arechar, A. A. et al. (2023), *Nature Human Behaviour* 7, 1502–1513 (`arechar-2023-nhb`).  
**Reproduction mode:** `anchor_mode: "translated"` (`original_lang: "stata"` for the regression and meta-analysis script `original/Analysis/230412 CR.do`, faithfully translated into R in `analysis/01_anchor/stata.R`; native R rerun of `original/Analysis/CovidCountryAUC.Rmd` and `bootstrap_fns.R` in `analysis/01_anchor/crowd.R` using public `data/raw/CR.csv` in place of the unreleased `CR.dta`).  
**Data availability:** Full (`reproduction_scope: "full"`). All 81 targets in `intake/targets.yaml` are computable from `data/raw/CR.csv` (`0` restricted/exempted `restricted_data` targets, `0` unavailable source records, `0` unquantified stochastic targets).

---

## Axis A Summary (Computational Reproduction)

- **Translated anchor vs. paper (`paper_vs_anchor`):** **79 of 81** computable targets reproduce **Exact** within printed rounding intervals or inequalities. The 2 non-exact targets are:
  1. `p4_ind_resp_z` (**Material discrepancy**): the translated anchor produces the signed Wald statistic `z = -4.630` (matching negative `b = -0.015`, 95% CI `[-0.022, -0.009]`, `p < 0.001`), whereas the paper prints unsigned `z = 4.630` (`results/tier2/T2-01.json`; reason for publishing the unsigned value remains unresolved).
  2. `p8_crowd_auc_most` (**Not reproducible**, `cause_code: "nonidentified"`): the paper states AUC exceeds `90%` at `k = 15` ratings in "almost all countries" without specifying a country count; the anchor finds `13/16` countries above `90%` at `k = 15` (`results/tier2/T2-02.json`).
- **Independent clean-room recode vs. paper (`paper_vs_recode`):** **57/81 Exact**, **9/81 Minor deviation**, **15/81 Material discrepancy**, **0 Not reproducible**. Every discrepancy traces to three documented specification differences verified in `T2-01` and `T2-02`: (i) `REML` pooling and Q-profile `I^2` intervals vs. Stata `metan`'s DerSimonian–Laird (`DL`) and `Heterogi` gamma intervals; (ii) delta-method ratio SEs vs. the original fixed-denominator ratio SEs for Prompt and Tips; (iii) literal screener-flag counting moving `78` zero-rating starts from `screened_out` (`20,138` vs. `20,216`) to `no_ratings` (`333` vs. `255`) with the exact same `34,286` rating contributors (`T2-02`), plus defining "almost all" as `14/16` countries (`k = 19` vs. published `k = 15`).
- **Prior work (`intake/prior_knowledge.md`):** Le Foll et al. (2025, I4R DP 277) previously reported an R reimplementation closely resembling Figs. 2–6 and noted preregistration-mapping and trial-order omissions; Arechar et al. (2023) published a competing-interests correction with no empirical changes.

---

## Scorecard (Focal Sub-Claims)

All focal sub-claims are open-data (`availability: "open"`), outcome-blind (`blinding: "outcome_blind"`), and evaluated on the common directional threshold `0` (or `0.80` for `C4`) with descriptive benchmark `δ = 0.5 × |anchor|` (`observed_benchmark`).

| Claim | Axis A (`paper_vs_anchor`) | Core check(s) & leg label | Axis C Label | Basis |
|---|---|---|---|---|
| **C1-A** (Pooled analytic style & accuracy motivations) | 30/30 Exact | `T1-01-C1-A`: `holds` (4/4 cells) | **Qualified** | computed |
| **C1-B** (Analytic style & accuracy motivations in every country) | 4/4 Exact | `T1-03-C1-B`: `indeterminate` (61/64 `holds`, 3 `indeterminate`) | **Indeterminate** | computed |
| **C2-A** (Pooled valuing democracy) | 7/7 Exact | `T1-01-C2-A`: `holds` | **Qualified** | computed |
| **C2-B** (Pooled individual responsibility) | 6/7 Exact, 1 Material (`p4_ind_resp_z` sign) | `T1-01-C2-B`: `holds` | **Qualified** | computed |
| **C2-C** (Valuing democracy in all countries) | 1/1 Exact | `T1-03-C2-C`: `weakened_uncertain` (15/16 `holds`, `cn` `weakened_uncertain`) | **Qualified** | computed |
| **C2-D** (Individual responsibility in most countries) | 1/1 Exact | `T1-03-C2-D`: `indeterminate` (5/16 `holds`, 11 `indeterminate`; `min: 9`) | **Indeterminate** | computed |
| **C3-A** (Pooled Prompt effect on sharing discernment) | 23/23 Exact | `T1-01-C3-A`: `holds` (2/2); `T1-02-C3-A`: `holds` | **Qualified** | computed |
| **C3-B** (Pooled Tips effect on sharing discernment) | 23/23 Exact | `T1-01-C3-B`: `holds` (2/2); `T1-02-C3-B`: `holds` | **Qualified** | computed |
| **C4** (Crowd AUC > 0.80 at 10 ratings in all countries) | 3/4 Exact, 1 Not reproducible (`p8_crowd_auc_most`) | `T1-04-C4`: `indeterminate` (13/16 `holds`, 3 `indeterminate`) | **Indeterminate** | computed |

*(Note: Every focal sub-claim lists at least one locked `unresolved_threats` item—post-task measurement, ceiling collinearity/U-shape, unobservable attrition, or missing education benchmarks—so none can read **Robust**.)*

---

## Claim-by-Claim Verdicts

### C1-A — Pooled analytic cognitive style and accuracy motivations (`Qualified`)

- **Comparison on common threshold (`b > 0`, 95% CI wholly above `0`, `b >= δ = 0.5 × anchor`, 0–1 discernment scale per SD):**
  - `pref_thinking` (`6 - nfc`): anchor `0.0370 [0.0301, 0.0438]` → `T1-01` shared-headline `0.0370 [0.0276, 0.0463]` (`SE × 1.37`, `GLS REML 0.0370 [0.0277, 0.0463]`); separate `T1-05` attentive-only `0.0331 [0.0275, 0.0386]`, attention-adjusted `0.0335 [0.0273, 0.0396]`.
  - `crt` (`CRT`): anchor `0.0335 [0.0263, 0.0407]` → `T1-01` shared-headline `0.0335 [0.0243, 0.0427]` (`SE × 1.28`, `GLS REML 0.0326 [0.0243, 0.0409]`); `T1-05` attentive-only `0.0297 [0.0229, 0.0365]`, attention-adjusted `0.0303 [0.0237, 0.0369]`.
  - `imp_accuracy`: anchor `0.0495 [0.0439, 0.0551]` → `T1-01` shared-headline `0.0495 [0.0397, 0.0593]` (`SE × 1.75`, `GLS REML 0.0478 [0.0385, 0.0570]`); `T1-05` attentive-only `0.0476 [0.0405, 0.0547]`, attention-adjusted `0.0466 [0.0415, 0.0517]`.
  - `evidence_cues` (`cues`): anchor `0.0345 [0.0276, 0.0413]` → `T1-01` shared-headline `0.0345 [0.0260, 0.0430]` (`SE × 1.24`, `GLS REML 0.0323 [0.0246, 0.0399]`); `T1-05` attentive-only `0.0328 [0.0262, 0.0394]`, attention-adjusted `0.0320 [0.0256, 0.0383]`.
- **Preferred analysis:** `T1-01` (shared-headline covariance across countries, choice `B1`: `Inferior`) is strictly preferred over independent pooling because stage-one clustering treats the 45 shared headlines as sampled. All four associations hold comfortably (`holds`), and headline-bootstrap SDs match the sandwich within `0.96–1.01`.
- **Label & scope:** **Qualified.** Withstood 1 of 1 core check (`T1-01` shared-headline covariance). Not testable here: single post-task measurement of predictors; ceiling pile-up (`47.5%` and `44.5%` at scale maximum) causing near-collinearity with extreme-response style for both accuracy-motivation items. Effect size was judged against a descriptive half-anchor benchmark.
- **Tested / Not tested:** Tested shared-headline cross-country dependence (`T1-01`) and pre-task attentiveness (`T1-05`, separate, `holds`). Not tested: post-task reverse influence, ceiling response-style confounding, ordinal rating models, national representativeness (authors' caveats on post-hoc status p. 3 and convenience sampling p. 9).
- **Files used:** `results/repro_anchor.json`, `results/concordance.json`, `results/tier1/T1-01.json`, `results/tier1/T1-05.json`, `results/verdicts.json`.

### C1-B — Analytic style and accuracy motivations in every country (`Indeterminate`)

- **Comparison on common threshold (`b > 0` in all 16 countries, 95% CI above `0`, `b >= δ = 0.5 × pooled`):**
  - Anchor sign counts: `16/16` positive for all four measures (`64/64` positive point estimates); 95% random-effects prediction intervals are wholly above zero for all four (`pref_thinking [0.0137, 0.0602]`, `crt [0.0078, 0.0592]`, `imp_accuracy [0.0350, 0.0639]`, `evidence_cues [0.0112, 0.0577]`).
  - `T1-03` unpooled per-country 95% CIs (intersection–union test): `61/64` cells `holds` (`16/16` `pref_thinking`, `16/16` `imp_accuracy`, `15/16` `evidence_cues`, `14/16` `crt`), and **3 cells `indeterminate`**: Argentina `crt` (`0.0100 [-0.0074, 0.0274]`), Spain `crt` (`0.0143 [-0.0076, 0.0362]`), and Argentina `evidence_cues` (`0.0107 [-0.0084, 0.0297]`). None excludes `δ` (`w/w_0` in `2.40–3.03`).
- **Criterion vs. estimate:** The shift from the paper's "in every country" statement to **Indeterminate** reflects replacing point-estimate sign counting (`B3`: `Equally defensible`) with per-country inferential intervals, not a reversal of estimates (every point estimate remains positive).
- **Label & scope:** **Indeterminate.** Withstood 0 of 1 core check (`T1-03` unresolved in 3 of 64 country-measure cells). Not testable here: single post-task measurement. Descriptive half-anchor benchmark.
- **Tested / Not tested:** Tested per-country conjunction intervals and prediction intervals (`T1-03`). Not tested: post-task measurement timing, convenience-sample transport.
- **Files used:** `results/tier1/T1-03.json`, `manuscript/figures/country-associations.png`, `results/verdicts.json`.

### C2-A — Pooled valuing democracy (`Qualified`)

- **Comparison on common threshold (`b > 0`, 95% CI above `0`, `b >= δ = 0.0226`):**
  - Anchor: `0.0452 [0.0351, 0.0553]` (`z = 8.80`, `p < 0.001`).
  - `T1-01` shared-headline (preferred, `B1`): `0.0452 [0.0336, 0.0568]` (`SE × 1.15`, `GLS REML 0.0427 [0.0320, 0.0533]`, bootstrap/sandwich ratio `0.99`).
  - `T1-05` (separate): attentive-only `0.0455 [0.0352, 0.0557]`; attention-adjusted `0.0422 [0.0328, 0.0517]` (`holds`).
- **Label & scope:** **Qualified.** Withstood 1 of 1 core check (`T1-01` shared-headline covariance). Not testable here: single post-task measurement. Descriptive half-anchor benchmark.
- **Tested / Not tested:** Tested shared-headline dependence (`T1-01`) and pre-task attentiveness (`T1-05`). Not tested: post-task influence, post-hoc single-item construct validity, convenience-sample transport (authors' caveats, pp. 3 and 9).
- **Files used:** `results/repro_anchor.json`, `results/concordance.json`, `results/tier1/T1-01.json`, `results/tier1/T1-05.json`, `results/verdicts.json`.

### C2-B — Pooled individual responsibility (`Qualified`)

- **Comparison on common threshold (`b < 0`, 95% CI wholly below `0`, `|b| >= δ = 0.0076`):**
  - Anchor: `-0.0152 [-0.0216, -0.0088]` (`z = -4.630`, `p < 0.001`; paper prints unsigned `z = 4.630`, `T2-01`).
  - `T1-01` shared-headline (preferred, `B1`): `-0.0152 [-0.0220, -0.0084]` (`SE × 1.05`, `GLS REML -0.0150 [-0.0219, -0.0081]`, bootstrap/sandwich ratio `0.98`).
  - `T1-05` (separate): attentive-only `-0.0136 [-0.0216, -0.0057]`; attention-adjusted `-0.0142 [-0.0204, -0.0081]` (`holds`).
- **Label & scope:** **Qualified.** Withstood 1 of 1 core check (`T1-01`). Not testable here: single post-task measurement; the authors' own quadratic fit shows a U-shaped curve that cannot be separated from midpoint/endpoint response patterns with one item. Descriptive half-anchor benchmark.
- **Tested / Not tested:** Tested shared-headline covariance (`T1-01`), pre-task attentiveness (`T1-05`), and the signed vs. unsigned printed `z` (`T2-01`, retrospective). Not tested: U-shape response-style separation, post-task measurement, national transport.
- **Files used:** `results/repro_anchor.json`, `results/concordance.json`, `results/tier1/T1-01.json`, `results/tier1/T1-05.json`, `results/tier2/T2-01.json`, `results/verdicts.json`.

### C2-C — Valuing democracy in all countries (`Qualified`)

- **Comparison on common threshold (`b > 0` in all 16 countries, 95% CI above `0`, `b >= δ = 0.0226`):**
  - Anchor sign count: `16/16` positive; 95% prediction interval `[0.0051, 0.0854]` (wholly > 0).
  - `T1-03` unpooled 95% CIs: `15/16` `holds`; **China** is `weakened_uncertain` (`0.0123 [-0.0008, 0.0253]`, crossing zero narrowly while reaching `δ = 0.0226` with width ratio `w/w_0 = 1.30 <= 1.5`).
- **Label & scope:** **Qualified.** Withstood 0 of 1 core check (`T1-03` `weakened_uncertain` via China). Not testable here: single post-task measurement. Descriptive half-anchor benchmark.
- **Tested / Not tested:** Tested per-country intersection–union intervals and prediction interval (`T1-03`). Not tested: post-task measurement, translation equivalence, convenience sampling.
- **Files used:** `results/tier1/T1-03.json`, `manuscript/figures/country-associations.png`, `results/verdicts.json`.

### C2-D — Individual responsibility in most countries (`Indeterminate`)

- **Comparison on common threshold (`b < 0` in at least 9 of 16 countries, Bonferroni partial-conjunction 99.375% CI wholly below `0`, `|b| >= δ = 0.0076`):**
  - Anchor sign count: `14/16` negative (Mexico `+0.0034` and South Africa `+0.0057` are positive; India `-0.00003` is near zero). The 95% prediction interval `[-0.0372, +0.0068]` includes zero.
  - `T1-03` partial-conjunction intervals: only **5 of 16** countries `holds` (Australia, Brazil, Egypt, Nigeria, United States); the remaining **11** are `indeterminate` (all include zero and reach `-0.0076`, with `w/w_0` in `2.64–4.31`). Both the locked Bonferroni partial-conjunction test (`p = 0.668`) and the unlabelled Simes partial-conjunction test (`p = 0.331`) fail to reject at `α = 0.05`.
- **Label & scope:** **Indeterminate.** Withstood 0 of 1 core check (`T1-03` unresolved: 9th-best cell is `indeterminate`). Not testable here: single post-task measurement. Descriptive half-anchor benchmark.
- **Tested / Not tested:** Tested Bonferroni and Simes partial-conjunction tests and prediction interval (`T1-03`). Not tested: post-task measurement, U-shaped response style, convenience sampling.
- **Files used:** `results/tier1/T1-03.json`, `manuscript/figures/country-associations.png`, `results/verdicts.json`.

### C3-A — Pooled Prompt effect on sharing discernment (`Qualified`)

- **Comparison on common threshold (`R > 0`, 95% CI above `0`, `R >= δ = 0.0856` on relative scale; raw `b6 > 0` for `T1-07`):**
  - Anchor (fixed denominator, independent DL): `0.1711 [0.0983, 0.2439]` (`z = 4.61`, `Q = 58.57`, `I^2 = 0.744`).
  - `T1-02` delta-method ratio variance (`B2`: `Error`): `0.1553 [0.0848, 0.2259]` (`z = 4.32`, `Q = 45.95`, `I^2 = 0.674`; `REML–HKSJ 0.1588 [0.0730, 0.2446]`). All 16 country baselines pass `D_lo > 0` (`min D_z = 4.07`), and all 16 Fieller CIs are bounded.
  - `T1-01` shared-headline covariance (`B1`: `Inferior`): fixed-denominator `0.1711 [0.0926, 0.2496]` (`SE × 1.08`, `GLS REML 0.1547 [0.0762, 0.2332]`); **combined delta + shared-headline (preferred)** `0.1553 [0.0780, 0.2327]` (`SE × 1.06`, `GLS REML 0.1102 [0.0510, 0.1694]`, bootstrap/sandwich ratio `1.16`). Both cells `holds`.
  - `T1-07` (separate, pre-registered raw scale, judged `holds`): `b6 = 0.0234 [0.0150, 0.0319]` (`z = 5.44`, `p = 5.3e-8`). Prompt minus Tips contrast (`b6 - b7`): raw `+0.0106 [0.0035, 0.0178]` (`p = 0.0034`); relative `+0.0694 [0.0155, 0.1233]` (`p = 0.0116`).
  - Retrospective `T2-03` (found after registration; does not alter label): restricting to complete 20-rating responders leaves the estimate virtually unchanged (`delta 0.1556 [0.0849, 0.2263]`; pre-rating loss `1.13%` in Prompt vs. `0.47%` in Sharing; total non-completion `3.25%` vs. `2.57%`).
  - Note on cross-country spread (`T1-03` extra): `14/16` countries have positive point estimates (Egypt `-0.1295`, Mexico `-0.0276`), and the 95% prediction interval `[-0.1056, +0.4478]` includes zero.
- **Label & scope:** **Qualified.** Withstood 2 of 2 core checks (`T1-01` shared-headline covariance on both fixed and delta denominators; `T1-02` delta-method ratio variance). Not testable here: unrecorded ratings among screened-in respondents who gave zero or fewer than 20 ratings. Descriptive half-anchor benchmark.
- **Tested / Not tested:** Tested delta-method ratio variance (`T1-02`), shared-headline dependence (`T1-01`), pre-registered raw scale and Prompt-minus-Tips contrast (`T1-07`), and complete-responder sensitivity (`T2-03`, retrospective). Not tested: missing potential outcomes under attrition, trial-order decay (presentation order not released), real-world sharing behaviour (authors' caveat, p. 9), and isolating attention from scrutiny/demand.
- **Files used:** `results/repro_anchor.json`, `results/concordance.json`, `results/tier1/T1-01.json`, `results/tier1/T1-02.json`, `results/tier1/T1-03.json`, `results/tier1/T1-07.json`, `results/tier2/T2-03.json`, `results/verdicts.json`.

### C3-B — Pooled Tips effect on sharing discernment (`Qualified`)

- **Comparison on common threshold (`R > 0`, 95% CI above `0`, `R >= δ = 0.0379` on relative scale; raw `b7 > 0` for `T1-07`):**
  - Anchor (fixed denominator, independent DL): `0.0757 [0.0412, 0.1102]` (`z = 4.30`, `Q = 14.54`, `I^2 = 0`).
  - `T1-02` delta-method ratio variance (`B2`: `Error`): `0.0710 [0.0351, 0.1068]` (`z = 3.88`, `Q = 12.83`, `I^2 = 0`; `REML–HKSJ 0.0710 [0.0349, 0.1071]`).
  - `T1-01` shared-headline covariance (`B1`: `Inferior`): fixed-denominator `0.0757 [0.0351, 0.1164]` (`SE × 1.18`, `GLS REML 0.0755 [0.0361, 0.1150]`); **combined delta + shared-headline (preferred)** `0.0710 [0.0296, 0.1123]` (`SE × 1.20`, `GLS REML 0.0652 [0.0260, 0.1044]`, bootstrap/sandwich ratio `1.08`). Both cells `holds`.
  - `T1-07` (separate, pre-registered raw scale, judged `holds`): `b7 = 0.0128 [0.0075, 0.0181]` (`z = 4.73`, `p = 2.2e-6`). Smaller than Prompt (`b6 - b7 = +0.0106`, `p = 0.0034`).
  - Retrospective `T2-03` (found after registration; does not alter label): complete responders give `delta 0.0698 [0.0339, 0.1056]` (pre-rating loss `0.74%`, total non-completion `3.05%`).
- **Label & scope:** **Qualified.** Withstood 2 of 2 core checks (`T1-01`, `T1-02`). Not testable here: unrecorded ratings among participants with zero or partial ratings. Descriptive half-anchor benchmark.
- **Tested / Not tested:** Tested delta-method ratio variance (`T1-02`), shared-headline dependence (`T1-01`), raw scale and Prompt-minus-Tips contrast (`T1-07`), and complete-responder sensitivity (`T2-03`, retrospective). Not tested: missing potential outcomes under attrition, trial-order decay, real-world sharing (p. 9), and equivalence testing of zero cross-country heterogeneity (no SESOI exists).
- **Files used:** `results/repro_anchor.json`, `results/concordance.json`, `results/tier1/T1-01.json`, `results/tier1/T1-02.json`, `results/tier1/T1-07.json`, `results/tier2/T2-03.json`, `results/verdicts.json`.

### C4 — Wisdom of crowds AUC thresholds (`Indeterminate`)

- **Comparison on common threshold (`AUC > 0.80` at `k = 10` in all 16 countries, 95% headline-level CI wholly above `0.80`):**
  - Anchor (`1,000` bootstrap draws on fixed 45 headlines) & exact expectation (`T1-04`): all `16/16` countries exceed `0.80` at `k = 10`, from India (`anchor 0.8073`, `exact 0.8073`) to the United Kingdom (`anchor 0.9742`, `exact 0.9741`).
  - `T1-04` headline-sampling DeLong 95% CIs (`B4`: `Equally defensible`): **13 of 16** countries `holds` (lower bounds `0.8169–0.9478`), while **3 countries are `indeterminate`** because their headline-level 95% CIs cross `0.80`: **India** (`0.8073 [0.7249, 0.8897]`), **Nigeria** (`0.8536 [0.7618, 0.9453]`), and **Saudi Arabia** (`0.8582 [0.7846, 0.9318]`). The stratified headline bootstrap (`B = 10,000`) flags the exact same 3 countries (`[0.7213, 0.8801]`, `[0.7522, 0.9296]`, `[0.7790, 0.9191]`).
  - Unlabelled `k = 15` (`0.90` threshold, "almost all countries"): **13 of 16** exact point estimates exceed `0.90` (India `0.8369`, Nigeria `0.8737`, Saudi Arabia `0.8868` fall short; `T2-02` shows reaching `14/16` takes `k = 19` and `15/16` takes `k = 35`), and only **3 of 16** DeLong 95% lower bounds exceed `0.90` (UK `0.9617`, US `0.9445`, Australia `0.9002`; under the stratified headline bootstrap, Australia's lower bound is `0.8945`, leaving only UK and US wholly above `0.90`). Zero countries have upper bounds below `0.90`.
- **Label & scope:** **Indeterminate.** Withstood 0 of 1 core check (`T1-04` unresolved in 3 of 16 countries at `k = 10`). Not testable here: national education-mix crowds (benchmarks missing for 5 countries, degree holders over-represented; authors' caveat, p. 9); no stated count for "almost all" at `k = 15`. Descriptive half-anchor benchmark.
- **Tested / Not tested:** Tested exact expectation (eliminating simulation noise) and headline-sampling uncertainty via DeLong and bootstrap intervals (`T1-04`), plus threshold selection rules (`T2-02`, retrospective). Not tested: rater-sampling variance (minor understatement of uncertainty), national education reweighting, ambiguous/non-COVID headlines, or deployment base rates (authors' caveat, p. 9).
- **Files used:** `results/repro_anchor.json`, `results/concordance.json`, `results/tier1/T1-04.json`, `results/tier2/T2-02.json`, `manuscript/figures/crowd-accuracy.png`, `results/verdicts.json`.

---

## Secondary Claims (Separate Diagnostics, No Focal Claim Vote)

- **SC2 — Prompt attention-mechanism correlations (`T1-06-SC2`: `holds`, separate; choice `B6`: `Inferior`):**
  - The anchor confirms the published Fig. 5b (`r = 0.762 [0.428, 0.913]`) and Fig. 5c (`r = 0.908 [0.838, 0.949]`) values use ratio Prompt effects despite captions and pre-registration describing raw differences, introducing a mechanical ratio correlation alone of `r = 0.543 [0.065, 0.818]`.
  - Nevertheless, all three locked diagnostic cells **hold**: Fig. 5b raw `b6` (`r = 0.708 [0.327, 0.891]`, pre-registered regression `b5` slope `0.160 [0.025, 0.295]`, `p = 0.024`), Fig. 5b split-control Sharing halves (`r = 0.610 [0.164, 0.849]`, `mcse_r = 0.006`), and Fig. 5c partial correlation within veracity (`r = 0.738 [0.565, 0.849]`; raw within veracity `r = 0.604 [0.374, 0.764]`; false headlines only `r = 0.746` relative / `0.455` raw; true headlines only `r = 0.856` relative / `0.787` raw). *Limit:* Does not separate attention from scrutiny/demand without a process measure.
- **SC3 — Belief in God and truth discernment (`T1-08-SC3`: `holds`, separate, `route: F1`; choice `B8`: `Equally defensible`):**
  - Coding direction agrees with the codebook (`agrees_with_codebook`: code 4 is modal in Egypt, Nigeria, Saudi Arabia, and the Philippines).
  - Fallback `F1` omitted Egypt (`3` disbelievers), Nigeria (`2`), and Saudi Arabia (`2`) for failing the `n >= 10` endpoint gate. Across the 13 passing countries, the categorical disbelief-to-belief endpoint contrast (`-0.0622 [-0.0830, -0.0414]`, negative in `13/13` countries) matches the linear fit's implied contrast (`-0.0631 [-0.0861, -0.0401]`). Intermediate contrasts show non-uniform spacing (`unsure` vs. `disbelief`: `+0.0028 [-0.0175, 0.0231]`; `no_stance` vs. `disbelief`: `-0.0508 [-0.0801, -0.0215]`).

---

## Contested Original Choices (Axis B)

| Choice | Position | Provisional | Summary basis |
|---|---|---|---|
| **B1** (Independent pooling across shared headlines) | **Inferior** | Inferior | Stage-one clustering models the 45 headlines as sampled; independent stage-two pooling omits the resulting positive cross-country covariance. |
| **B2** (Fixed-denominator ratio SE for C3) | **Error** | Error | Ratios of two jointly estimated coefficients require delta-method (or Fieller) variance; dividing only the numerator SE omits denominator variance and covariance. |
| **B3** (Sign counting for country qualifiers) | **Equally defensible** | Equally defensible | Paper asserts consistency of sign with dot plots rather than per-country significance; conjunction tests are a defensible literal alternative. |
| **B4** (Fixed-headline crowd AUC intervals) | **Equally defensible** | Equally defensible | Fixed-bank accuracy is coherent and qualified on p. 9; headline-sampling intervals are needed for general-headline claims on p. 8. |
| **B5** (Retaining pre-task attention failures) | **Equally defensible** | Equally defensible | Pre-registration excludes only the two initial screeners, not the in-survey attention check. |
| **B6** (Ratio scaling & veracity pooling in Fig. 5b/c) | **Inferior** *(changed)* | Equally defensible | Anchor rerun confirms Fig. 5b/c correlate ratios while captions (p. 7) and pre-registration specify raw differences, adding an undisclosed shared denominator (`mechanical r = 0.543`). |
| **B7** (Relative vs. pre-registered raw scale in C3) | **Equally defensible** | Equally defensible | Relative change is a valid scale disclosed in Fig. 5a/d captions, though raw `b6`, `b7`, and `b6 - b7` were pre-registered. |
| **B8** (Linear coding of 4-category belief item) | **Equally defensible** | Equally defensible | Codebook direction is confirmed (`T1-08`); linear vs. categorical coding reflects a standard parsimony–flexibility trade-off. |

---

## Findings Ranked by Belief Update (Including Confirmations)

1. **Crowd accuracy thresholds do not generalize country-by-country beyond the fixed 45 headlines (`C4`: `Indeterminate`; `T1-04`, `T2-02`).** While all 16 countries exceed `0.80` at `k = 10` on this specific 45-headline bank, adding headline-sampling uncertainty leaves India (`[0.725, 0.890]`), Nigeria (`[0.762, 0.945]`), and Saudi Arabia (`[0.785, 0.932]`) unresolved at `0.80`. At `k = 15` (`0.90` threshold), `13/16` point estimates exceed `0.90` (short in India, Nigeria, Saudi Arabia) and only `3/16` DeLong lower bounds (`2/16` bootstrap) exceed `0.90`.
2. **"In most countries" for individual responsibility is unresolved by per-country inference (`C2-D`: `Indeterminate`; `T1-03`).** Although `14/16` point estimates are negative, only `5/16` countries (Australia, Brazil, Egypt, Nigeria, US) exclude zero at the Bonferroni partial-conjunction level (`p = 0.668`; Simes `p = 0.331`), and the 95% prediction interval crosses zero (`[-0.037, +0.007]`).
3. **Confirmation — Both experimental interventions survive correcting both analytical defects simultaneously (`C3-A`, `C3-B`: `Qualified`; `T1-01`, `T1-02`, `T1-07`, `T2-03`).** Fixing the fixed-denominator variance error (`B2`) lowers the pooled Prompt estimate modestly (`0.171 → 0.155`) and Tips slightly (`0.076 → 0.071`); adding shared-headline cross-country covariance (`B1`) widens intervals by `6–20%`, yet both remain clearly positive (`Prompt 0.155 [0.078, 0.233]`, `GLS REML 0.110 [0.051, 0.169]`; `Tips 0.071 [0.030, 0.112]`, `GLS REML 0.065 [0.026, 0.104]`), hold on the pre-registered raw scale (`b6 = 0.023`, `b7 = 0.013`, with `Prompt > Tips` by `0.011`, `p = 0.0034`), and survive restriction to complete 20-rating responders (`T2-03`). High cross-country heterogeneity for Prompt (`95%` prediction interval `[-0.106, +0.448]`) and hypothetical sharing remain key scope limits.
4. **Confirmation — All six pooled individual-difference associations survive shared-headline dependence and pre-task attention adjustments (`C1-A`, `C2-A`, `C2-B`: `Qualified`; `T1-01`, `T1-05`).** Shared-headline covariance inflates pooled SEs by `5–75%` (largest for `imp_accuracy`, `× 1.75`), yet all six pooled 95% CIs stay far from zero, match the headline bootstrap (`ratio 0.96–1.01`) and `GLS REML`, and barely move when restricting to or adjusting for `pass_Attention1` (`T1-05`). Post-task measurement, ceiling pile-up (`imp_accuracy`, `evidence_cues`), and U-shaped curvature (`ind_resp`) remain unresolved design limits.
5. **Strict "in every / all countries" qualifiers for `C1` and democracy are nearly—but not completely—confirmed country by country (`C1-B`: `Indeterminate`, `C2-C`: `Qualified`; `T1-03`).** All `80/80` point estimates are positive and all five 95% prediction intervals lie wholly above zero, while `76/80` unpooled country 95% CIs exclude zero; four individual cells cross zero narrowly (Argentina `crt` and `evidence_cues`, Spain `crt`, China `democracy`).
6. **Mechanism correlations (`SC2`) hold despite an undisclosed ratio departure (`T1-06`, `B6`: `Inferior`).** Using the ratio in Fig. 5b/c despite captions describing raw differences creates a substantial mechanical baseline correlation (`r = 0.543`), yet the correlation survives raw scaling (`r = 0.708`), split-control Sharing halves (`r = 0.610`), and within-veracity conditioning (`r = 0.738`).
7. **Confirmation — Computational reproducibility is high (`79/81` Exact) and categorical belief coding confirms the linear slope (`T1-08`, `T2-01`, `T2-02`).** The only numerical discrepancy in the translated anchor is the unsigned printed `z = 4.630` for `ind_resp` (true signed `-4.630`); `T1-08` confirms the codebook direction and finds a `-0.062` disbelief-to-belief discernment gap across the 13 countries with `>= 10` disbelievers (`13/13` negative).
