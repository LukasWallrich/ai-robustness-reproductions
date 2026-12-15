# Verdicts: Wald, Abraham, Pike & Galinsky (2024)

Wald, K. A., Abraham, M., Pike, B. E., & Galinsky, A. D. (2024). Gender differences in climbing up the ladder: Why experience closes the ambition gender gap. *Psychological Science*, 35(11), 1287–1307.

- **Reproduction scope (Axis A):** Full (`anchor_mode: "native"`, `original_lang: "r"`, `0` restricted or unavailable targets). Primary R notebooks ran natively; the auxiliary 9-line Stata Figure 3 script was faithfully translated to R (`analysis/01_anchor/figure3.R`, and `anchor_mode: "translated"` on `T1-03` cell (i)).
  - Paper vs. native anchor: **249/250 Exact**, 1 Material discrepancy (`s1_fig2_close_exp_lo`: prose prints `5` years vs. reproduced `6` years; `T2-01` shows `cut(..., include.lowest = TRUE)` places year 5 in quintile 2 `[3, 5]` and quintile 3 at `[6, 8]`, matching `quintile_exper2` on all 25,646 rows).
  - Paper vs. blind clean-room recode: **249/250 Exact**, 1 Material discrepancy (`s1_fig2_close_exp_lo`).
  - Anchor vs. recode: **246/250 Exact**, 2 Not reproducible (`s2m_self_b`, `s2m_other_b` from `bootstrap` vs. `iterative` method tags; `T2-02` confirms `Exact` once matched, diff `<= 2.18e-9`), 2 Material discrepancy (`s2m_self_ci_hi`, `s2m_other_ci_lo` from `norm` vs. `perc` bootstrap intervals; `T2-02` confirms both move inside tolerance when `norm` intervals are computed on the saved recode draws).
  - Focal-claim targets only (`paper_vs_anchor`): **50/50 Exact** for C1, **25/25 Exact** for C2, **21/21 Exact** for C3.
- **Engine verification:** `verdict_engine.py verdicts --study .` and `--check` agreed with hand-computed labels on all 42/42 cells, 11/11 legs, and 3/3 claims.

---

## Scorecard

| Claim | Axis A (focal targets) | Axis C label | Core checks | Key separate checks |
|---|---|---|---|---|
| **C1** (Study 1 field panel) | 50/50 Exact | **Qualified** | `T1-01` (`holds`), `T1-02` (`indeterminate`) | `T1-03` (`weakened_uncertain`, prior-informed), `T1-04` (`indeterminate`, infeasible rebuild gate; `T2-03` sensitivity passes) |
| **C2** (Study 2 vignette moderation) | 25/25 Exact | **Qualified** | `T1-06` (`weakened_uncertain`) | `T1-05` (`holds`), `T1-09` (`weakened_uncertain`) |
| **C3** (Study 2 mediation) | 21/21 Exact | **Qualified** | `T1-07` (`holds`, correction) | `T1-05` (`holds`), `T1-08` (`weakened_uncertain`), `T1-09` (`holds`) |

**Axis B (contested choices, judged once per choice on method and design):**
- **Inferior (2):** `B4` (reading probability closure from link-scale derivatives and overlapping at-means intervals instead of testing the probability difference directly); `B8` (inferring self-expectations mattered more than others' expectations from one significant and one non-significant indirect effect without testing their contrast).
- **Original preferred (1):** `B5` (excluding imputed early-bird/lame-duck years from eligibility and the experience clock when appointment dates are unavailable).
- **Equally defensible (8):** `B1` (shared vs. office-specific experience curves), `B2` (person vs. state CR2 clustering), `B3` (global quadratic vs. spline/truncated window), `B6` (no free-response filter in released script; blinded coding found 0 nonsensical items), `B7` (separate 5% vs. simultaneous inference across two equal decision measures), `B9` (preregistered contrast-code vs. factorial mediation), `B10` (pooling over counterbalanced order), `B11` (normal vs. percentile bootstrap intervals).

---

## Claim C1: Early-Career Gender Gap and Experience Slope in U.S. Political Officeholders

- **Label:** **Qualified** (`availability: open`).
- **Strongest supported sentence:** In the released 1920–2016 panel of sitting U.S. House members, lieutenant governors, attorneys general, and secretaries of state (25,646 person-years; 6,439 names), early-career women ran for U.S. senator or governor less often than men and had a steeper estimated experience slope across years 1–9 under person clustering and office-specific experience curves, but state-level small-sample (CR2/Satterthwaite) clustering makes every focal estimate indeterminate because sparse late-career female tenure collapses effective degrees of freedom, and probability-scale narrowing weakens into uncertainty under spline, truncated-tenure, and even-year fixed-effect models.
- **Scope:** Withstood 1 of 2 outcome-blind core checks (`T1-01` office-specific experience curves); `T1-02` (state CR2/Satterthwaite clustering) is indeterminate. Untested components (`unresolved_threats`): exact name-and-state linkage without an identity key (surname changes), conflation of candidacy with party nomination and differential risk-pool survival (credited by authors, p. 16), unreleased exact appointment dates and pre-1920 runs, and absence statements ("no gap at higher experience", "no slope difference after year 9") with no informed equivalence margin. Benchmarks (`δ = 0.5 × anchor`) are descriptive within this sample.
- **Prior knowledge:** Akhtar & Seri (2026, I4R DP 300) previously reproduced Table 2 Model 1 (and Tables S2–S3) and reported 15/16 specifications holding with one failure in an even-year indicator model (reconstructed in `T1-03`). `T1-01`, `T1-02`, probability-scale contrasts in `T1-03`, and `T1-04`/`T2-03` are new here.

### Original vs. Alternative Estimates on a Common Threshold (`δ = 0.5 × anchor`, 95% CIs)

| Check / Cell | Role (Standing) | Rerun Anchor (95% CI) | Alternative (95% CI) | Margin `δ` | Width Ratio `w/w₀` | Cell Label |
|---|---|---|---|---:|---:|---|
| **T1-01** `female_gap` (`-f`) | Core (eq. def.) | 1.480 [0.637, 2.323] | 1.599 [0.741, 2.457] | 0.740 | 1.02 | `holds` |
| **T1-01** `fxe` (`g`) | Core (eq. def.) | 0.264 [0.057, 0.470] | 0.284 [0.081, 0.488] | 0.132 | 0.98 | `holds` |
| **T1-01** `deriv_y01` → `deriv_y09` | Core (eq. def.) | 0.243 [0.058, 0.429] → 0.080 [0.021, 0.139] | 0.263 [0.080, 0.446] → 0.091 [0.031, 0.151] | 0.122 → 0.040 | 0.99–1.04 | `holds` (all 9 yrs) |
| **T1-02** `female_gap_state_cr2` (`df = 1.90`) | Core (eq. def.) | 1.480 [0.637, 2.323] | 1.480 [-0.442, 3.401] | 0.740 | 2.28 | `indeterminate` |
| **T1-02** `fxe_state_cr2` (`df = 2.50`) | Core (eq. def.) | 0.264 [0.057, 0.470] | 0.264 [-0.083, 0.610] | 0.132 | 1.68 | `indeterminate` |
| **T1-02** `deriv_y01` → `deriv_y09` (`df = 2.44`→`1.17`) | Core (eq. def.) | 0.243 [0.058, 0.429] → 0.080 [0.021, 0.139] | 0.243 [-0.074, 0.560] → 0.080 [-0.204, 0.364] | 0.122 → 0.040 | 1.71–4.81 | `indeterminate` (all 9 yrs) |
| **T1-03** `gap_m1_ame` (pp, yrs 1–5; translated anchor) | Separate (eq. def., prior) | 0.92 [0.53, 1.30] | 1.41 [0.81, 2.00] | 0.46 | 1.54 | `holds` |
| **T1-03** `slope_m1_ame` (pp/yr, yrs 1–10; translated anchor) | Separate (eq. def., prior) | 0.15 [0.001, 0.30] | 0.23 [0.01, 0.45] | 0.08 | 1.44 | `holds` |
| **T1-03** `gap_spline` (`F1: ns df=3`, pp) | Separate (eq. def., prior) | 1.41 [0.81, 2.00] | 1.35 [0.75, 1.95] | 0.70 | 1.00 | `holds` |
| **T1-03** `slope_spline` (`F1: ns df=3`, pp/yr) | Separate (eq. def., prior) | 0.23 [0.01, 0.45] | 0.14 [-0.05, 0.33] | 0.12 | 0.86 | `weakened_uncertain` |
| **T1-03** `gap_le20` (`E <= 20`, pp) | Separate (eq. def., prior) | 1.41 [0.81, 2.00] | 1.32 [0.72, 1.93] | 0.70 | 1.01 | `holds` |
| **T1-03** `slope_le20` (`E <= 20`, pp/yr) | Separate (eq. def., prior) | 0.23 [0.01, 0.45] | 0.12 [-0.11, 0.35] | 0.12 | 1.05 | `weakened_uncertain` |
| **T1-03** `gap_evenfe` (even yrs + FEs, pp) | Separate (eq. def., prior) | 1.41 [0.81, 2.00] | 1.10 [0.45, 1.75] | 0.70 | 1.10 | `holds` |
| **T1-03** `slope_evenfe` (even yrs + FEs, pp/yr) | Separate (eq. def., prior) | 0.23 [0.01, 0.45] | 0.08 [-0.11, 0.26] | 0.12 | 0.85 | `weakened_uncertain` |
| **T1-04** `female_gap_eb0`, `fxe_eb0` | Separate (stress test) | 1.480, 0.264 | Infeasible (rebuild key gate: 1 NBSP name / 3 rows) | — | — | `indeterminate` |

- **Criterion vs. estimate separation and preferred analysis:** In `T1-02`, point estimates are identical to Model 1; the loss of precision comes strictly from CR2/Satterthwaite degrees of freedom collapsing (`1.17–2.50`) under state-level leverage. Under asymptotic state clustering (`state_anchor_type`: `g = 0.264 [0.076, 0.451]`), two-way `NameState` + state-year clustering (`[0.063, 0.464]`), `NameState` alone (`[0.057, 0.470]`), and person `HC3` jackknife (`[0.055, 0.472]`), all 9 derivative years remain strictly positive; leave-one-runner-out across all 57 female candidates shifts `g` by at most `0.050`. For `B4`, direct probability-scale contrasts (`T1-03`, preferred over link-scale derivatives and overlapping at-means bands) show the early-career probability gap is consistent across all four models, whereas the narrowing slope weakens into uncertainty once the global quadratic is relaxed or truncated (`le20` link-scale `g = 0.119 [-0.120, 0.358]`, `p = .329`; `spline` joint Wald `χ²(3) = 8.46`, `p = .037`). In `T1-01` reported cells, `gender_x_year` preserves `g = 0.267 [0.058, 0.475]`, adding `Year_c:(E+E²)` puts `g = 0.220 [-0.0006, 0.441]`, and restricting to House (`n = 19,587`) weakens `g` similarly without (`0.171 [-0.104, 0.445]`) and with (`0.163 [-0.111, 0.437]`) the race control, showing Table S4's loss of significance is driven by the House restriction rather than race. For `T1-04`/`B5` (original exclusion preferred), retrospective ticket `T2-03` confirms that restoring the single NBSP spelling reconciles all 25,646 keys (`max_change <= 5.0e-15`), with `eb0` (`-f = 1.544 [0.699, 2.389]`, `g = 0.276 [0.068, 0.483]`) and `clock_all_service` (`-f = 1.538 [0.673, 2.403]`, `g = 0.276 [0.067, 0.485]`) slightly larger than the anchor.
- **Files used:** `results/repro_anchor.json`, `results/repro_recode.json`, `results/concordance.json`, `results/tier1/T1-01.json`–`T1-04.json`, `results/tier2/T2-01.json`, `T2-03.json`, `T2-04.json`, `protocol/amendments.md`, `manuscript/figures/experience-slopes.png`.

---

## Claim C2: Experimental Moderation of Willingness to Run by Stated Experience and Gender

- **Label:** **Qualified** (`availability: open`).
- **Strongest supported sentence:** In the vignette experiment with 413 employed U.S. MTurk adults, low stated tenure (3 vs. 12 years) reduced women's reported likelihood of running more than men's under the marginal 5% test, and blinded free-response screening found zero nonsensical responses, but accounting for simultaneous testing across the two equally preregistered decision measures (likelihood rating and binary choice) moves the rating interaction interval just across zero into uncertainty.
- **Scope:** Withstood 0 of 1 core check (`T1-06` simultaneous two-measure inference: `weakened_uncertain`). Untested components (`unresolved_threats`): upstream exclusions and repeat participation prior to the 430-row export (redacted IPs/coordinates, empty platform IDs, no recruitment log) and parity at high experience (absence statement with no informed equivalence margin). Construct limits: hypothetical consulting-firm vignette and stated intention rather than observed career choice (credited by authors, p. 16), with measured participant gender. Benchmarks (`δ = 0.5 × anchor`) are descriptive.
- **Prior knowledge:** Akhtar & Seri (2026, I4R DP 300) reproduced Study 2's preregistered analyses computationally; `T1-05`, `T1-06`, and `T1-09` are new here.

### Original vs. Alternative Estimates on a Common Threshold (`δ = 0.5 × anchor`)

| Check / Cell | Role (Standing) | Rerun Anchor (95% CI) | Alternative (CI) | Margin `δ` | Width Ratio `w/w₀` | Cell Label |
|---|---|---|---|---:|---:|---|
| **T1-06** `int_rating_simul` (1–5 rating `L`) | Core (eq. def.) | 0.509 [0.045, 0.974] | 0.509 [-0.001, 1.020] (95% family; 96.86% indiv.) | 0.255 | 1.10 | `weakened_uncertain` |
| **T1-06** `int_choice_simul` (reported; logit `-β₃`) | Reported | 0.767 [-0.044, 1.579] | 0.767 [-0.123, 1.658] (95% family) | — | — | Reported only |
| **T1-05** `int_rating_exA` (0 Cat. A removed) | Separate (eq. def.) | 0.509 [0.045, 0.974] | 0.509 [0.045, 0.974] (identity) | 0.255 | 1.00 | `holds` |
| **T1-05** `contrast_rating_exA` (Welch contrast) | Separate (eq. def.) | 0.593 [0.332, 0.853] | 0.593 [0.332, 0.853] (identity) | 0.296 | 1.00 | `holds` |
| **T1-09** `int_rating_choice_first` (`n = 210`) | Separate (stress test) | 0.509 [0.045, 0.974] | 0.342 [-0.304, 0.989] | 0.255 | 1.39 | `weakened_uncertain` |

- **Criterion vs. estimate separation:** In `T1-06`, the point estimate (`0.509`, `SE = 0.236`, marginal `p = .0318`) does not change at all; only the critical threshold shifts from `t(409) = 1.966` to `2.160` (`c = 2.152` given the empirical paired-influence correlation `ρ = 0.802` between the rating and binary-choice interaction statistics), nudging the lower limit from `+0.045` to `-0.001`. Under `T1-05`, removing even the 11 Category B items (intelligible responses without a reason; `n = 402`) keeps the marginal rating interaction positive (`0.476 [0.003, 0.948]`, `p = .0485`) and the focal contrast strong (`0.599 [0.335, 0.863]`). Under `T1-09`, the rating interaction is larger when expectations preceded choice (`0.743 [0.069, 1.417]`, `n = 203`) than when choice came first (`0.342 [-0.304, 0.989]`, `n = 210`), but the three-way order interaction is not distinguishable from zero (`-0.401 [-1.332, 0.530]`, `p = .398`; binary choice `-0.457 [-2.105, 1.192]`, `p = .587`).
- **Files used:** `results/repro_anchor.json`, `results/repro_recode.json`, `results/concordance.json`, `results/tier1/T1-05.json`, `T1-06.json`, `T1-09.json`.

---

## Claim C3: Self-Expectations vs. Colleagues' Expectations Mediation Pathway

- **Label:** **Qualified** (`availability: open`).
- **Strongest supported sentence:** Under the reported contrast comparing low-experience women with the other three cells pooled, the indirect pathway on binary choice through self-expectations is directly confirmed to be larger than the pathway through colleagues' expectations (+13.0 percentage points, 95% normal bootstrap CI [4.2, 21.8]), and this contrast holds under percentile intervals, scale variations, blinded free-response screening, and when expectations precede choice; however, in the preregistered factorial moderated-mediation model that separates gender-specific experience effects from the pooled experience main effect, both the self-expectations index of moderated mediation and the pathway difference include zero.
- **Scope:** Withstood 1 of 1 core check (`T1-07`, `correction`: direct test of the difference between indirect effects). Untested components (`unresolved_threats`): observational mediator–outcome identification (expectations were measured, not manipulated), absence of an indirect effect via colleagues' expectations (untested without an equivalence margin), and upstream Study 2 exclusions/repeat participation. Construct limits: hypothetical vignette intentions and stated tenure (authors, p. 16). Benchmarks (`δ = 0.5 × anchor`) are descriptive.
- **Prior knowledge:** Akhtar & Seri (2026, I4R DP 300) reproduced the reported mediation computationally; `T1-05`, `T1-07`, `T1-08`, and `T1-09` are new here.

### Original vs. Alternative Estimates on a Common Threshold (`δ = 0.5 × anchor`, probability scale in percentage points)

| Check / Cell | Role (Standing) | Rerun Anchor (95% CI) | Alternative (95% CI) | Margin `δ` | Width Ratio `w/w₀` | Cell Label |
|---|---|---|---|---:|---:|---|
| **T1-07** `diff_norm` (`a₂b₂ - a₁b₁`, normal boot) | Core (correction) | 12.98 (`w₀` from `-ind₁`: [8.32, 22.74]) | 12.98 [4.22, 21.81] | 6.49 | 1.22 | `holds` |
| **T1-07** `diff_perc` (reported; percentile boot) | Reported | 12.98 | 12.98 [5.07, 22.40] | — | — | Reported only |
| **T1-05** `ind_self_exA` (`-a₁b₁`, 0 Cat. A) | Separate (eq. def.) | 15.51 [8.32, 22.74] | 15.51 [8.32, 22.74] (identity) | 7.76 | 1.00 | `holds` |
| **T1-08** `imm_self_norm` (`-a₃ₛb₁`, factorial) | Separate (eq. def.) | 15.51 [8.32, 22.74] | 7.93 [-2.23, 17.98] | 7.76 | 1.40 | `weakened_uncertain` |
| **T1-08** `imm_self_perc` (`-a₃ₛb₁`, factorial perc) | Separate (eq. def.) | 15.51 [8.32, 22.74] | 7.93 [-1.90, 18.34] | 7.76 | 1.40 | `weakened_uncertain` |
| **T1-08** `imm_diff_norm` (`IMM_other - IMM_self`) | Separate (eq. def.) | 12.98 (`w₀` = 14.41) | 7.22 [-1.74, 16.10] | 6.49 | 1.24 | `weakened_uncertain` |
| **T1-08** `imm_diff_perc` (`IMM_other - IMM_self`, perc) | Separate (eq. def.) | 12.98 (`w₀` = 14.41) | 7.22 [-0.89, 17.08] | 6.49 | 1.25 | `weakened_uncertain` |
| **T1-09** `ind_self_choice_last` (`-a₁b₁`, exp. first) | Separate (stress test) | 15.51 [8.32, 22.74] | 18.07 [6.88, 29.40] | 7.76 | 1.56 | `holds` |

- **Preferred analysis and decomposition:** Testing the explicit difference `a₂b₂ - a₁b₁` (`T1-07`, preferred under `B8`) resolves the original missing contrast and confirms `diff > 0` across normal (`[4.22, 21.81]`), percentile (`[5.07, 22.40]`), 4-item colleague scale (`diff_4item = 15.75 [6.24, 25.29]` norm), and skills-omitted (`diff_noskills = 10.74 [2.62, 18.86]` norm) specifications, with zero seed sensitivity (`seed 2024`: `[4.29, 21.77]`). However, `T1-08` shows why the pooled contrast overstates gender-specific mediation: in the preregistered 4-cell factorial model, low experience lowers choice through self-expectations for **both** men (`-11.45 pp [-17.96, -4.95]`) and women (`-19.38 pp [-28.18, -10.48]`), leaving the gender difference (`IMM_self = -7.93 pp [-17.98, +2.23]`) and single-mediator IMM (`-9.28 pp [-20.76, +2.33]` self; `-3.17 pp [-12.84, +6.62]` others) uncertain; second-stage gender interactions are near zero (`b1f = +0.010 [-0.111, 0.128]`, `b2f = +0.014 [-0.121, 0.151]`), and the within-cell-slope bridge (`self = -15.28 [-22.79, -8.48]`, `diff = +11.87 [4.22, 21.14]`) confirms the contrast-code effect is not an artifact of confounding `b`-paths. Under `T1-09`, mediation is present in both `Choice_order` arms (`choice_last`: `-18.07 [-29.40, -6.88]`; `choice_first`: `-11.91 [-21.68, -2.37]`; difference `Δ = +6.15 [-8.11, 21.66]`, not order-dependent), and the `DV_order` difference is also non-significant (`+6.63 [-10.92, 24.53]`).
- **Files used:** `results/repro_anchor.json`, `results/repro_recode.json`, `results/concordance.json`, `results/tier1/T1-05.json`, `T1-07.json`, `T1-08.json`, `T1-09.json`, `results/tier2/T2-02.json`, `manuscript/figures/indirect-effects.png`.

---

## Findings Ranked by Impact on a Reader's Belief (Confirmations Included)

1. **Confirmation — C3's direct contrast of indirect effects holds (`T1-07`, Core Correction).** The paper's comparative claim ("self-expectations more than others' expectations") lacked a statistical test of the difference (`B8`, Inferior). Adding `diff := a2*b2 - a1*b1` directly confirms a positive gap of `+13.0 pp` (`[4.2, 21.8]` normal; `[5.1, 22.4]` percentile), stable across seeds, scale item definitions (`diff_4item`, `diff_noskills`), and measurement order (`T1-09`), preserving the contrast-code reading of C3.
2. **Qualification — Preregistered factorial moderated mediation weakens C3's gender-specific mechanism into uncertainty (`T1-08`, Separate).** The abstract frames C3 as "the increased self-confidence of experienced women that reduced the gender gap," yet only the pooled contrast code was reported. When the preregistered 4-cell factorial model is estimated, self-expectations mediate the experience effect for both men (`-11.5 pp`) and women (`-19.4 pp`), so the gender-specific index of moderated mediation (`-7.9 pp [-18.0, +2.2]`) and the moderated pathway contrast (`+7.2 pp [-1.7, +16.1]`) both include zero.
3. **Qualification — State-level small-sample clustering makes Study 1's entire focal pattern indeterminate (`T1-02`, Core).** Point estimates are unchanged, but clustering by state with CR2/Satterthwaite adjustment collapses effective degrees of freedom to `1.17–2.50` because late-career female tenure is concentrated in very few states, widening every 95% CI by `1.68×` to `4.81×` across zero. Asymptotic state clustering, two-way person/state-year clustering, and leave-one-runner-out checks all remain positive across years 1–9, showing the indeterminacy reflects extreme state-level leverage rather than broad state-level correlation.
4. **Qualification — Probability-scale gap narrowing in Study 1 depends on the global quadratic extrapolation (`T1-03`, Separate, prior-informed).** The early-career probability gap (years 1–5) holds robustly (`1.10–1.41 pp`) across all four specifications, including the natural spline, `E <= 20`, and even-year fixed effects. By contrast, the yearly narrowing slope across years 1–10 weakens into uncertainty under the spline (`0.14 pp/yr [-0.05, 0.33]`), `E <= 20` (`0.12 pp/yr [-0.11, 0.35]`), and even-year fixed effects (`0.08 pp/yr [-0.11, 0.26]`).
5. **Confirmation — Study 1's focal gap and year 1–9 slope differences withstand office-specific experience curves (`T1-01`, Core).** Allowing each of the four feeder offices to have its own quadratic tenure trajectory slightly strengthens every focal estimate (`-f`: `1.480 → 1.599`; `g`: `0.264 → 0.284`; all 9 derivative years `holds`), ruling out office-mix confounding of the experience curve. The reported House-only decomposition also shows Supplement Table S4's null stems from restricting to House members rather than adjusting for race.
6. **Qualification — Simultaneous inference across Study 2's two equal decision measures shifts the rating interaction marginally across zero (`T1-06`, Core).** Because the preregistration gave the 1–5 rating (`p = .032`) and binary choice (`p = .064`) equal standing, calibrating a joint 95% family-wise interval (`ρ = 0.802`, `c = 2.152`) shifts the unchanged rating interaction (`0.509`) from `[0.045, 0.974]` to `[-0.001, 1.020]` (`weakened_uncertain`), separating a threshold change from any change in the effect estimate.
7. **Confirmation — High computational reproducibility across both studies (Axis A, `T2-01`, `T2-02`).** All 96 focal-claim targets (`50` C1, `25` C2, `21` C3) and `249/250` overall targets reproduce exactly in both the native R anchor and independent blind clean-room recode. The single paper discrepancy (`s1_fig2_close_exp_lo`: printed `5` vs. `6`) is a descriptive prose boundary mismatch (`T2-01`) with no effect on any inferential claim.
8. **Confirmation — Blinded free-response screening (`T1-05`) and service-start boundary sensitivity (`T2-03`) do not undermine the findings.** Two independent blinded coders found zero nonsensical/bot-like responses among the 413 Study 2 participants (leaving C2 and C3 unchanged by identity, and still positive even when 11 Category B responses are removed). For Study 1, after resolving a 1-name UTF-8 nonbreaking-space mismatch (`T2-03`), including flagged early-bird years or counting all service years leaves `-f` and `g` slightly larger than the original model.
9. **Diagnostic — Measurement order in Study 2 does not reverse mediation and yields an inconclusive rating-interaction split (`T1-09`, Separate).** Self-expectations mediation remains clearly positive in the arm where expectations preceded choice (`18.1 pp [6.9, 29.4]`) with no significant order difference (`Δ = +6.2 pp [-8.1, 21.7]`). The rating interaction is weaker in the choice-first arm (`0.342 [-0.304, 0.989]`), but the three-way order interaction is non-significant (`p = .398`), consistent with reduced power from halving the sample.
