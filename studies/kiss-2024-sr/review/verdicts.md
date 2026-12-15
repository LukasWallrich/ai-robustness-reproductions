# Verdicts: Kiss & Linnell (2024), *Scientific Reports* 14:9485

**Study:** `kiss-2024-sr` — Kiss, L., & Linnell, K. J. (2024), "The role of mood and arousal in the effect of background music on attentional state and performance during a sustained attention task."  
**Reproduction mode:** `methods_recode` (`original_lang: none`, `reproduction_scope: full`, 0 restricted/exempted targets). No original analysis code was released; computational reproduction rests on two independent clean-room reconstructions from the published Methods and the two public trial workbooks (`106` and `77` participants; `36,040` and `26,180` trials).  
**Engine verification:** `verdict_engine.py verdicts --study .` and `--check` agree exactly with hand-recomputed labels on all 18 legs and all 4 focal claims. No published critique, replication, or reanalysis of these two 2024 experiments was found prior to analysis (`intake/prior_knowledge.md`).

---

## Executive Scorecard

| Claim | Axis A (primary clean-room recode vs print, `paper_vs_anchor`) | Axis C Verdict (`verdicts.json`) | Strongest supported plain sentence |
|---|---|---|---|
| **C1** | 5 Exact, 5 Minor, 12 Material / 22 computable (0 unavailable) | **Indeterminate** | In habitual background-music listeners, self-selected music reliably reduced mind-wandering in both experiments and increased task-focus in Experiment 2 under by-participant random slopes, while Experiment 1 task-focus became uncertain, leaving the joint claim indeterminate. |
| **C2** | 4 Exact, 7 Minor, 20 Material / 31 computable (0 unavailable) | **Indeterminate** | Once participant-level heterogeneity in the music effect is modelled, neither faster reaction times nor higher external distraction can be established in either experiment; moreover, Experiment 1's arithmetic-mean RT advantage depends on long right-tail pauses and vanishes on response speed, and low-alertness external distraction is not established. |
| **C3** | 34 Exact, 2 Minor, 20 Material / 56 computable (0 unavailable) | **Indeterminate** | Music reliably raised self-rated mood and alertness in both experiments under random slopes, and simple mediation held for mind-wandering vs task-focus and most Experiment 2 outcomes across participant resampling, within-person splitting, and categorical rating coding; however, four of twelve simple indirect effects became uncertain under participant resampling, leaving the all-twelve claim indeterminate. |
| **C4** | 16 Exact, 2 Minor, 3 Material / 21 computable (0 unavailable) | **Indeterminate** | Five of six mood-first serial indirect effects survived participant resampling and all six held under within-person splitting, with paired order contrasts and cross-lagged rating models generally favouring mood before alertness; however, Experiment 1 mind-wandering vs external distraction became uncertain under participant resampling and the reverse-order absence claim is untestable, leaving C4 indeterminate. |

**Overall Axis A summary (130 computable targets, 0 unavailable, 0 restricted):**
- `paper_vs_anchor` (Gaussian LMM + timed covariate + row-bootstrap PROCESS): **59 Exact**, **16 Minor deviation**, **55 Material discrepancy**, 0 Unquantified, 0 Not reproducible.
- `paper_vs_recode` (logit `MASS::glmmPQL` + timed covariate + row-bootstrap PROCESS): **60 Exact**, **16 Minor deviation**, **54 Material discrepancy**, 0 Unquantified, 0 Not reproducible.
- `anchor_vs_recode`: **100 Exact**, **30 Not reproducible** (all 30 are the 6 binary thought-probe models where `anchor` used Gaussian REML `optimizer` and `recode` used logit PQL `iterative`; confirmed by controlled refits in `results/tier2/T2-01.json`, `< 2e-8` agreement with both).
- Non-reproducing blocks against the paper (all unresolved without original code/masks): (i) `rt_excluded_points` (`333` go-only / `345` all trials vs `1,084` printed); (ii) Gaussian mixed-model `df`, `se`, and `t` (`df` `917–7,531` printed vs `4,541–32,492` REML intercept-only); (iii) binary state models (model family/link unspecified in print); (iv) Exp 1 `mwtf` indirect effects (both recodes agree exactly with each other yet exceed print by `0.025–0.090` log-odds); and (v) Exp 1 `arousal -> RT` simple IE printed as `+0.153` despite its own printed 95% CI `[-7.835, -3.226]` (both recodes yield `-5.297`).

---

## Axis B: Contested Original Choices

| Choice | Original choice | Position | Methodological basis (design & method, not moved estimates) |
|---|---|---|---|
| **B1** | Participant and order random intercepts only for a within-person treatment | **Inferior** | Treating repeated probes/trials from one continuous exposure as independent inflates Type I error when participant slopes vary (Barr et al., 2013; Schielzeth & Forstmeier, 2009). Printed binary `df` (`6,358`/`4,618`) and SEs match intercept-only fits; printed Gaussian `df` (`917–7,531`) remain far above random-slope `df` (`76–105`) and SEs 3×–5× below random-slope SEs, confirming by-participant treatment slopes were not modelled. Preferred: `(1 + absent | ID) + (1 | order)` (`T1-01`). |
| **B2** | Two-level presentation order as random intercept, no fixed period term | **Equally defensible** | Crossover convention favours a fixed period term, but sequences are near-balanced (`51/55`, `38/39`) with identical block structure across periods. |
| **B3** | Row-level probe bootstrap for indirect effects | **Error** | Nonparametric bootstrap must resample independent units (participants, not repeated probes; Davison & Hinkley, 1997; Field & Welsh, 2007). Where point estimates reproduce print, printed CI widths closely match row-level resampling rather than participant resampling. Preferred: participant-cluster bootstrap (`T1-03`). |
| **B4** | Pooled single-level paths mixing within- and between-person slopes | **Equally defensible** | Pooled paths conflate levels under within-person exposure, yet the paper does not formally specify a multilevel estimand and binary within-person splitting on small outcome-selected subsets is an approximation. |
| **B5** | Inferring mediator order from significance counts across equivalent concurrent serial models | **Inferior** | Counting significant vs non-significant equivalent models without contrasting them (Gelman & Stern, 2006) and omitting five of six reverse-order estimates cannot establish order; both ratings are concurrent (alertness rated before mood). Preferred: direct paired order contrast plus temporal lags (`T1-05`). |
| **B6** | Arithmetic mean of go RTs in 100–5,000 ms with >5,000 ms deleted | **Equally defensible** | Arithmetic mean is legitimate if multi-second pauses count as performance; capping, tighter ceilings, log RT, and response speed (`1000/RT`, Basner & Dinges, 2011) are equally defensible summaries without event logs clarifying >5,000 ms values. |
| **B7** | Linear equally spaced scoring of 1–5 mood and alertness ratings | **Equally defensible** | Interval scoring is conventional; categorical parallel mediators (`T1-09`) assume less and permit non-linear arousal relations without requiring equal psychometric intervals. |

---

## Claim-by-Claim Verdicts

All estimates below are oriented so the **claimed direction is positive**. Common threshold for every directional check: **95% interval** excluding zero AND point estimate at least **δ = 0.5 × rerun anchor** (descriptive benchmark: "below half the estimate in this sample", never equivalence). Where `benchmark_difference_ci` is reported (`T1-04`, `T1-09`), exclusion of `δ` is judged on the paired participant-bootstrap interval of `alt − 0.5 × pooled`.

### Claim C1 — Music decreased mind-wandering and increased task-focus (both experiments)

- **Label:** **Indeterminate** (`basis: computed`).
- **Scope:** Withstood 1 of 2 core checks (fixed period term, `T1-02`). Unresolved under the correction check for by-participant random music slopes (`T1-01`). Not testable here: differential carryover / treatment × period interaction (including withdrawal in habitual listeners) and unverified at-home playback compliance / expectancy. Margin is a descriptive sample benchmark.
- **Preferred analysis:** `T1-01` (by-participant random music slope, `B1: Inferior`), because music is applied once per period per participant and slope SDs are large (`1.63–1.82` log-odds).

| Cell | Printed (`b`, `SE`, `p`) | Locked Anchor (`glmer`, 95% CI) | `δ` (`0.5×b₀`) | `T1-01` Random Slope (95% CI, label) | `T1-02` Fixed Period (95% CI, label) | `T1-08` First-Period Welch (sep., 95% CI) |
|---|---|---|---|---|---|---|
| `e1_mw` | `0.437` (`0.066`, `<.001`) | `0.408` `[0.283, 0.533]` | `0.204` | `0.800` `[0.387, 1.212]` **holds** | `0.400` `[0.274, 0.525]` **holds** | `0.015` `[-0.077, 0.107]` `indet.` (cross `+0.064`) |
| `e1_tf` | `0.181` (`0.064`, `.005`) | `0.194` `[0.080, 0.309]` | `0.097` | `0.284` `[-0.070, 0.637]` **indet.** (`3.10× w₀`) | `0.194` `[0.080, 0.308]` **holds** | `-0.038` `[-0.142, 0.065]` `indet.` (cross `+0.036`) |
| `e2_mw` | `0.741` (`0.085`, `<.001`) | `0.740` `[0.583, 0.898]` | `0.370` | `0.860` `[0.429, 1.291]` **holds** | `0.741` `[0.583, 0.898]` **holds** | `0.085` `[-0.024, 0.195]` `indet.` (cross `+0.102`) |
| `e2_tf` | `0.382` (`0.078`, `<.001`) | `0.406` `[0.270, 0.543]` | `0.203` | `0.423` `[0.021, 0.825]` **holds** | `0.405` `[0.268, 0.541]` **holds** | `-0.053` `[-0.179, 0.072]` `indet.` (excl. cross `+0.073`) |

- **Cross-checks & companion fits:** `T1-01` leave-one-participant-out jackknife confirms `e1_mw` (`[0.077, 0.739]`), `e2_mw` (`[0.332, 1.149]`), `e2_tf` (`[0.035, 0.777]`), and uncertainty on `e1_tf` (`[-0.101, 0.490]`). `T1-02` slope+period companion matches `T1-01` (`e1_tf`: `0.290 [-0.061, 0.641]`). Adding `time_on_task` (`T2-01`, retrospective) shifts anchor log-odds by `<= 0.013`.
- **Tested / Not tested:** Tested participant slope heterogeneity (`T1-01`), common period shift (`T1-02`), and first-period between-subject comparison (`T1-08`, where both TF point estimates reverse sign and Exp 2 excludes the crossover estimate). Not tested: carryover/withdrawal, compliance/expectancy, generalisation beyond habitual listeners (authors' caveat, p. 16), and exact original binary model specification.
- **Files used:** `results/concordance.json`, `results/tier1/T1-01.json`, `results/tier1/T1-02.json`, `results/tier1/T1-08.json`, `results/tier2/T2-01.json`.

---

### Claim C2 — Music led to faster RT while increasing low-arousal external-distraction states (both experiments)

- **Label:** **Indeterminate** (`basis: computed`).
- **Scope:** Withstood 1 of 2 core checks (fixed period term, `T1-02`). Unresolved on all four voting cells under the by-participant random-slope correction (`T1-01`). Not testable here: differential carryover/withdrawal, compliance/expectancy, whether the ED probe option captures hearing the music itself, and the unreconstructed RT exclusion mask (`1,084` printed vs `333` go / `345` all trials). Margin is a descriptive sample benchmark.
- **Preferred analysis:** `T1-01` (`B1: Inferior`), with `T1-06` (`B6: Equally defensible`) showing scale/tail sensitivity of RT and `T1-07` probing the low-alertness ED wording.

| Cell | Printed (`b`, `SE`, `p`) | Locked Anchor (95% CI) | `δ` (`0.5×b₀`) | `T1-01` Random Slope (95% CI, label) | `T1-02` Fixed Period (95% CI, label) | `T1-01` Jackknife CI (no vote) |
|---|---|---|---|---|---|---|
| `e1_rt` (ms) | `7.785` (`3.928`, `.047`) | `7.571` `[1.403, 13.739]` | `3.786` | `7.344` `[-23.038, 37.726]` **indet.** (`4.93×`) | `8.034` `[1.863, 14.205]` **holds** | `[-21.159, 36.301]` (1 deletion reverses sign to `-3.71`) |
| `e2_rt` (ms) | `8.100` (`3.733`, `.030`) | `7.455` `[1.287, 13.622]` | `3.727` | `7.492` `[-15.680, 30.665]` **indet.** (`3.76×`) | `7.798` `[1.638, 13.959]` **holds** | `[-15.699, 30.609]` |
| `e1_ed` (log-odds) | `0.454` (`0.077`, `<.001`) | `0.441` `[0.290, 0.591]` | `0.220` | `0.348` `[-0.0002, 0.697]` **indet.** (`2.32×`, `p=.0501`) | `0.439` `[0.289, 0.589]` **holds** | `[0.057, 0.824]` (excl. 0) |
| `e2_ed` (log-odds) | `0.278` (`0.087`, `.001`) | `0.273` `[0.113, 0.434]` | `0.137` | `0.135` `[-0.333, 0.602]` **indet.** (`2.91×`) | `0.292` `[0.129, 0.456]` **holds** | `[-0.130, 0.677]` |
| `e1_qualifier` (pts) | `0.962` (`0.037`, `<.001`) | `0.691` `[0.633, 0.749]` | — | *(not under core check)* | *(not under core check)* | `[0.575, 0.806]` |
| `e2_qualifier` (pts) | `0.818` (`0.035`, `<.001`) | `0.530` `[0.472, 0.589]` | — | *(not under core check)* | *(not under core check)* | `[0.381, 0.680]` |

- **Separate diagnostic checks on C2 (do not alter claim label):**
  - **`T1-06` (RT tail, trial type & scale — leg label `does_not_hold`, intercept-only model):** In **Experiment 1**, capping `>5,000 ms` pauses (`cap5000`) nearly doubles the advantage to `13.64 ms [6.11, 21.17]` (`holds`; 15 participants have `>5,000 ms` go RTs, one accounting for 48.5% of them) and `allresp` gives `8.77 ms [2.77, 14.78]` (`holds`), whereas trimming long tails or transforming scale weakens the effect: `cut3000` `3.65 ms [-1.09, 8.39]`, `cut2000` `1.33 ms [-2.42, 5.08]`, `log` `3.18 ms [-0.04, 6.39]` (all `weakened_uncertain`), and `speed` (`1000/RT`) drops to `0.64 ms [-2.11, 3.37]` (**`does_not_hold`**, excluding `δ = 3.79 ms`). In **Experiment 2**, all 6 variants `hold` (`cap5000` `7.10`, `cut3000` `7.28`, `cut2000` `6.50`, `log` `5.66`, `speed` `4.04`, `allresp` `8.11 ms`, all `lo > 0` under intercept-only models).
  - **`T1-07` (joint ED & alertness `<= k`, 99.5% Bonferroni — leg label `indeterminate`):** All 8 cutpoint cells (`k = 1..4`, both experiments) and both `k = 5` totals (`+0.047 [-0.012, 0.107]`; `+0.036 [-0.041, 0.112]`) include zero. Descriptively, disjoint contributions by alertness level `1..5` are `[+0.008, +0.002, +0.022, +0.011, +0.005]` (Exp 1) and `[-0.005, +0.001, +0.032, +0.007, +0.001]` (Exp 2), placing most extra ED at midpoint alertness `3` rather than low alertness `1–2`.
  - **`T1-08` (first-period Welch — leg label `indeterminate`):** `e2_p1_ed` `holds` (`+0.130 [0.048, 0.213]`, exceeding crossover `+0.036`); `e1_p1_ed` (`+0.060 [-0.004, 0.125]`), `e1_p1_rt` (`+50.1 [-30.4, 130.5]`), and `e2_p1_rt` (`-16.0 [-62.4, 30.4]`) are `indeterminate`. Within-sequence RT contrasts (`T1-02`) show huge period slowing (`+12.5 ms`, `+23.8 ms` in Period 2): music-first RT advantage is `+20.5`/`+31.6 ms` while absent-first is `-4.4`/`-16.0 ms`.
- **Files used:** `results/concordance.json`, `results/tier1/T1-01.json`, `results/tier1/T1-02.json`, `results/tier1/T1-06.json`, `results/tier1/T1-07.json`, `results/tier1/T1-08.json`, `results/tier2/T2-01.json`.

---

### Claim C3 — Music raised mood and alertness, and each separately mediated music's effects on attentional state and RT (both experiments)

- **Label:** **Indeterminate** (`basis: computed`).
- **Scope:** Withstood 2 of 5 core checks (`T1-01` random slopes on mood/alertness main effects; `T1-02` fixed period term). Unresolved under `T1-03` (participant-bootstrap correction), `T1-04` (within-person path split), and `T1-09` (categorical rating coding). Not testable here: carryover/withdrawal, compliance/expectancy, concurrent self-report ordering/shared method variance, and post-treatment outcome-selected row subsets. Margin is a descriptive sample benchmark.
- **Preferred analysis:** `T1-01` for main effects (`B1: Inferior`) and `T1-03` for mediation inference (`B3: Error`), read alongside `T1-04` and `T1-09` (`B4`, `B7: Equally defensible`).

**Part A — Main effects of music on mood and alertness (1–5 rating points):**

| Cell | Printed (`b`, `SE`, `p`) | Locked Anchor (95% CI) | `T1-01` Random Slope (95% CI, label) | `T1-02` Fixed Period (95% CI, label) | `T1-08` First-Period Welch (sep.) |
|---|---|---|---|---|---|
| `e1_mood` | `0.476` (`0.028`, `<.001`) | `0.476` `[0.440, 0.512]` | `0.476` `[0.332, 0.620]` **holds** | `0.476` `[0.440, 0.512]` **holds** | `0.448` `[0.128, 0.769]` **holds** |
| `e1_arousal` | `0.174` (`0.026`, `<.001`) | `0.185` `[0.146, 0.225]` | `0.185` `[0.055, 0.315]` **holds** | `0.188` `[0.148, 0.227]` **holds** | `0.059` `[-0.290, 0.407]` `indet.` |
| `e2_mood` | `0.435` (`0.031`, `<.001`) | `0.415` `[0.377, 0.453]` | `0.415` `[0.259, 0.572]` **holds** | `0.414` `[0.376, 0.452]` **holds** | `0.247` `[-0.033, 0.526]` `indet.` |
| `e2_arousal` | `0.201` (`0.032`, `<.001`) | `0.201` `[0.157, 0.245]` | `0.201` `[0.070, 0.332]` **holds** | `0.201` `[0.156, 0.245]` **holds** | `-0.113` `[-0.448, 0.223]` `indet.` |

**Part B — Twelve simple indirect effects (log-odds for `mwtf`/`mwed`, ms for `rt`; oriented positive):**

| Cell | Printed IE `[CI]` | Anchor Row Boot `[CI]` | `T1-03` Part. Boot `[CI]` (label) | `T1-04` Within-Person `[CI]` (label) | `T1-09` Categorical `[CI]` (label) |
|---|---|---|---|---|---|
| `e1_mood_mwtf` | `0.153` `[0.125, 0.184]` | `0.178` `[0.145, 0.214]` | `0.178` `[0.098, 0.280]` **holds** | `0.162` `[0.087, 0.256]` **holds** | `0.187` `[0.096, 0.304]` **holds** |
| `e1_arousal_mwtf` | `0.126` `[0.087, 0.167]` | `0.192` `[0.124, 0.259]` | `0.192` `[0.038, 0.344]` **holds** | `0.227` `[0.066, 0.404]` **holds** | `0.191` `[0.032, 0.362]` **holds** |
| `e1_mood_mwed` | `0.064` `[0.019, 0.111]` | `0.063` `[0.019, 0.111]` | `0.063` `[-0.057, 0.199]` **indet.** | `0.017` `[-0.091, 0.113]` **indet.** | `0.076` `[-0.057, 0.223]` **indet.** |
| `e1_arousal_mwed` | `0.018` `[0.005, 0.034]` | `0.018` `[0.005, 0.034]` | `0.018` `[-0.011, 0.068]` **indet.** | `0.043` `[0.004, 0.100]` **holds** | `0.008` `[-0.065, 0.077]` **indet.** |
| `e1_mood_rt` | `10.297` `[5.283, 15.611]` | `10.297` `[5.330, 15.671]` | `10.297` `[-3.561, 27.393]` **indet.** | `10.075` `[2.638, 18.595]` **holds** | `10.158` `[-5.440, 29.094]` **indet.** |
| `e1_arousal_rt` | `-0.153`* `[3.226, 7.835]` | `5.297` `[3.172, 7.719]` | `5.297` `[0.529, 12.531]` **holds** | `8.893` `[2.629, 17.403]` **holds** | `4.898` `[-1.120, 13.311]` **indet.** |
| `e2_mood_mwtf` | `0.293` `[0.237, 0.354]` | `0.293` `[0.239, 0.354]` | `0.293` `[0.153, 0.465]` **holds** | `0.194` `[0.092, 0.334]` **holds** | `0.258` `[0.126, 0.423]` **holds** |
| `e2_arousal_mwtf` | `0.367` `[0.254, 0.487]` | `0.367` `[0.258, 0.485]` | `0.367` `[0.133, 0.664]` **holds** | `0.407` `[0.200, 0.669]` **holds** | `0.322` `[0.098, 0.670]` **holds** |
| `e2_mood_mwed` | `0.138` `[0.079, 0.202]` | `0.138` `[0.077, 0.202]` | `0.138` `[-0.012, 0.320]` **indet.** | `0.167` `[0.050, 0.308]` **holds** | `0.120` `[-0.031, 0.313]` **indet.** |
| `e2_arousal_mwed` | `0.173` `[0.119, 0.232]` | `0.173` `[0.119, 0.233]` | `0.173` `[0.066, 0.330]` **holds** | `0.157` `[0.059, 0.292]` **holds** | `0.189` `[0.057, 0.353]` **holds** |
| `e2_mood_rt` | `13.335` `[8.818, 18.333]` | `13.335` `[8.863, 18.310]` | `13.335` `[4.520, 24.465]` **holds** | `14.125` `[7.584, 21.728]` **holds** | `12.647` `[3.808, 24.713]` **holds** |
| `e2_arousal_rt` | `8.699` `[5.752, 11.981]` | `8.699` `[5.773, 12.030]` | `8.699` `[3.144, 15.917]` **holds** | `9.779` `[4.251, 15.788]` **holds** | `7.104` `[0.317, 15.961]` **holds** (20k) |

*\*`e1_med_arousal_rt` is printed as `+0.153` with 95% CI `[-7.835, -3.226]` (unoriented), a sign conflict between printed point estimate and CI; oriented here as `-0.153` with CI `[3.226, 7.835]`. Exp 2 `T1-09` was extended to 20,000 draws per the locked MCSE precision rule triggered by `e2_arousal_rt` (`5k` lower limit `0.088 <= 2 × 0.128`).*

- **Separate diagnostic (`T1-05-C3`, lag-1 forward/reverse, leg label `indeterminate`) & Tier 2 (`T2-02`, retrospective):** Only 3 of 12 forward lag-1 slopes exclude zero (`e2_lag_mood_mwtf` `+0.150 [0.008, 0.319]`, `e2_lag_mood_rt` `+15.93 [0.84, 30.64]`, `e2_lag_arousal_rt` `+15.11 [3.87, 28.49]`). Notably, for `arousal` and `mwtf` in BOTH experiments, the forward lag is near zero (`-0.012`, `-0.011`) while the *reverse* lag (`TF vs MW` at probe `k−1` predicting alertness at probe `k`) excludes zero positively (`+0.068 [0.018, 0.120]` in Exp 1; `+0.091 [0.034, 0.149]` in Exp 2). *Found after registration (`T2-02`, from `PX-03`):* on eligible go-probe rows, direct and indirect RT components sum identically to the probe-level total (`-3.69 ms [-40.23, 26.70]` in Exp 1; `-13.57 ms [-43.64, 14.82]` in Exp 2), with opposite-signed direct point estimates in Exp 1 only (`+6.61`, `+1.61`, `+3.12 ms`) and every direct 95% interval wide around zero.
- **Files used:** `results/concordance.json`, `results/tier1/T1-01.json`, `results/tier1/T1-02.json`, `results/tier1/T1-03.json`, `results/tier1/T1-04.json`, `results/tier1/T1-05.json`, `results/tier1/T1-08.json`, `results/tier1/T1-09.json`, `results/tier2/T2-02.json`.

---

### Claim C4 — Serial mediation was mostly confined to mood first and alertness second (both experiments)

- **Label:** **Indeterminate** (`basis: computed`).
- **Scope:** Withstood 1 of 2 core checks (within-person path split, `T1-04`, all 6 cells held). Unresolved under the participant-bootstrap correction (`T1-03`, 5 of 6 cells held, `e1_ser_ma_mwed` indeterminate). Not testable here: concurrent self-reports / reverse causation, post-treatment outcome-selected subsets, the reverse-order absence statement (5 of 6 arousal-first estimates unprinted and no equivalence margin), and non-linear scoring of ratings inside the serial chain. Margin is a descriptive sample benchmark.
- **Preferred analysis:** `T1-03` (`B3: Error`) for inference, alongside `T1-04` (`B4: Equally defensible`) and `T1-05` (`B5: Inferior`) for testing mediator order directly.

| Cell | Printed IE `[CI]` | Anchor Row Boot `[CI]` | `T1-03` Part. Boot `[CI]` (label) | `T1-04` Within-Person `[CI]` (label) | `T1-05` Order Contrast `MA − AM` (sep., `[CI]`) |
|---|---|---|---|---|---|
| `e1_ser_ma_mwtf` | `0.229` `[0.199, 0.262]` | `0.319` `[0.268, 0.374]` | `0.319` `[0.188, 0.469]` **holds** | `0.242` `[0.145, 0.357]` **holds** | `0.348` `[0.200, 0.515]` **holds** |
| `e1_ser_ma_mwed` | `0.041` `[0.011, 0.070]` | `0.041` `[0.012, 0.070]` | `0.041` `[-0.039, 0.133]` **indet.** | `0.064` `[0.028, 0.109]` **holds** | `0.038` `[-0.053, 0.145]` `indet.` |
| `e1_ser_ma_rt` | `8.420` `[5.594, 11.467]` | `8.420` `[5.692, 11.447]` | `8.420` `[2.273, 15.648]` **holds** | `10.083` `[5.690, 15.597]` **holds** | `8.048` `[1.307, 16.610]` **holds** |
| `e2_ser_ma_mwtf` | `0.429` `[0.355, 0.515]` | `0.429` `[0.357, 0.512]` | `0.429` `[0.241, 0.705]` **holds** | `0.272` `[0.151, 0.448]` **holds** | `0.442` `[0.241, 0.747]` **holds** |
| `e2_ser_ma_mwed` | `0.156` `[0.118, 0.200]` | `0.156` `[0.118, 0.198]` | `0.156` `[0.065, 0.290]` **holds** | `0.139` `[0.066, 0.252]` **holds** | `0.158` `[0.059, 0.306]` **holds** |
| `e2_ser_ma_rt` | `9.738` `[7.092, 12.710]` | `9.737` `[7.096, 12.752]` | `9.737` `[4.142, 16.724]` **holds** | `7.640` `[4.436, 11.520]` **holds** | `8.959` `[2.534, 16.365]` **holds** |

- **Reverse-order & cross-lagged diagnostics (`T1-03`, `T1-05-C4`):** Under participant resampling, only 1 of 6 arousal-first serial products excludes zero (`e1_ser_am_mwtf`: `-0.029 [-0.064, -0.003]`, opposite sign to mood-first, matching the printed `-0.029 [-0.043, -0.017]` which the paper described as "Similarly" supporting serial mediation); the other five are near zero (`e1_mwed` `0.002`, `e1_rt` `0.372`, `e2_mwtf` `-0.013`, `e2_mwed` `-0.002`, `e2_rt` `0.779`). In `T1-05` Family (b), lagged mood predicts subsequent alertness more strongly than lagged alertness predicts subsequent mood in **both** experiments (`e1_crosslag`: `γ_MA = 0.104 [0.051, 0.158]`, `γ_AM = 0.046 [0.003, 0.091]`, `Δ = 0.057 [0.014, 0.100]`, **holds**; `e2_crosslag`: `γ_MA = 0.152 [0.107, 0.192]`, `γ_AM = 0.084 [0.034, 0.137]`, `Δ = 0.068 [0.005, 0.123]`, **holds**). Under `T1-04` within-person splitting, all 6 paired `MA − AM` order contrasts exclude zero (`e1_order_mwed` within-person: `0.069 [0.029, 0.121]`).
- **Files used:** `results/concordance.json`, `results/tier1/T1-03.json`, `results/tier1/T1-04.json`, `results/tier1/T1-05.json`.

---

## Findings Ranked by Belief Update (Including Confirmations)

1. **The headline RT speedup and external-distraction increase (C2) do not survive participant-level modelling, and Experiment 1's RT advantage sits in long lapses rather than typical speed.** Adding the missing by-participant random music slope (`T1-01`, `B1: Inferior`) widens RT 95% intervals nearly 4×–5× (`e1_rt`: `7.3 ms [-23.0, 37.7]`, `p = .63`; `e2_rt`: `7.5 ms [-15.7, 30.7]`, `p = .52`), with a single participant deletion reversing Experiment 1's RT sign (`-3.7 ms`), and renders both ED contrasts uncertain (`e1_ed`: `p = .0501`; `e2_ed`: `p = .57`). Independently (`T1-06`), Experiment 1's intercept-only RT advantage vanishes on response speed (`0.64 ms [-2.11, 3.37]`, `does_not_hold`) and doubles when `>5,000 ms` lapses are capped (`13.6 ms`), while `T1-07` finds no participant-level evidence that extra ED occurred at low alertness (most excess ED sat at midpoint alertness `3`).
2. **Confirmed: music reliably increases self-rated mood and alertness (C3 main effects) and reduces mind-wandering (C1 half) across both experiments.** Even after adding by-participant random slopes (`T1-01`), adjusting for period (`T1-02`), and running leave-one-participant-out jackknifes, mood (`+0.48 [0.33, 0.62]`, `+0.42 [0.26, 0.57]`), alertness (`+0.19 [0.06, 0.32]`, `+0.20 [0.07, 0.33]`), and lower mind-wandering (`+0.80 [0.39, 1.21]`, `+0.86 [0.43, 1.29]` log-odds) all hold solidly in both experiments.
3. **Task-focus gains (C1) are confirmed in Experiment 2 under random slopes, but become uncertain in Experiment 1 and reverse sign in first-period contrasts.** With random slopes (`T1-01`), `e2_tf` holds (`+0.42 [0.02, 0.83]`) while `e1_tf` crosses zero (`+0.28 [-0.07, 0.64]`, `p = .12`, jackknife `[-0.10, 0.49]`). In Period 1 alone (`T1-08`), task-focus point estimates are negative in both experiments (`-0.038`, `-0.053`), with Experiment 2's Welch CI excluding the crossover estimate (`+0.073`), flagging a possible carryover or withdrawal contribution.
4. **Confirmed core mediation pattern with key precision and causal caveats (C3 & C4).** Replacing the invalid row bootstrap (`B3: Error`) with participant resampling (`T1-03`) widens intervals 2.6×–3.0× and makes 4 of 12 simple products (`e1_mood_mwed`, `e1_arousal_mwed`, `e1_mood_rt`, `e2_mood_mwed`) and 1 of 6 mood-first serial products (`e1_ser_ma_mwed`) indeterminate. Yet the core `MW vs TF` simple and mood-first serial paths and most Experiment 2 paths hold across participant resampling (`T1-03`), within-person path splitting (`T1-04`, where 11/12 simple and 6/6 serial products hold!), and categorical rating coding (`T1-09`, 7/12 hold). Moreover, direct paired contrasts (`T1-05`: 5/6 pooled, 6/6 within-person) and cross-lagged rating regressions (both experiments) favour mood preceding alertness rather than the reverse—though concurrent measurement and reverse `TF -> alertness` lags in both experiments leave causal direction between ratings and attentional state unestablished.
5. **Confirmed: crossover period effects are large for RT vigilance fatigue, yet near-balanced sequences keep the overall music contrast nearly invariant to period adjustment (`T1-02`).** Reaction times slowed markedly in Period 2 (`+12.5 ms` Exp 1; `+23.8 ms` Exp 2), creating opposite within-sequence raw contrasts (`+20.5`/`+31.6 ms` music-first vs `-4.4`/`-16.0 ms` absent-first), but adding `period_c` leaves all 12 music contrasts virtually unchanged (all 12 hold under intercept-only models, and `slope_and_period` matches `T1-01`).
6. **Unresolved provenance gaps in the released record constrain exact computational reproduction.** Without analysis code, exclusion flags, or event logs, the `1,084` printed RT exclusions (`333` go / `345` all trials observed), fractional Gaussian `df` (`917–7,531`), Exp 1 `mwtf` mediation offsets, and the printed sign contradiction on `e1_med_arousal_rt` (`+0.153` vs CI `[-7.835, -3.226]`) cannot be resolved from the public deposit. *(Retrospective Tier 2 `T2-01` confirms the 30 `anchor_vs_recode` differences stem solely from Gaussian LMM vs logit PQL estimation on the same timed design; retrospective `T2-02` shows opposing direct/indirect RT point estimates in Exp 1 only, with wide direct CIs including zero.)*
