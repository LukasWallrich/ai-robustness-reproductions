# Verdicts: Pooled Worker Effort and Mediation Effects Withstand Locked Specification Checks, While Design Limits Qualify Causal Scope and Leave the Manager Feedback Claim Untested

**Study:** Heiserman & Simpson (2023), *Nature Human Behaviour* (`10.1038/s41562-023-01703-9`).  
**Reproduction mode:** `anchor_mode = translated` (`original_lang = stata`, plus the publisher Excel workbook `41562_2023_1703_MOESM4_ESM.xlsx`, translated line-by-line into R 4.6.1 rather than run natively in Stata 14.2); `reproduction_scope = partial` (3 Study 6 recruitment-count records are omitted from the public release; no formal data restriction or exemption applies).  
**Axis A overall (computable targets):** Across 136 computable targets (excluding 3 unavailable Study 6 recruitment counts: `p1_n_managers`, `tab1_s6_n_total`, `p8_s6_n_total`), `paper_vs_anchor` matches 121 Exact, 6 Minor deviations, 9 Material discrepancies, and 0 Not reproducible; the independent clean-room recode (`paper_vs_recode`) matches 109 Exact, 10 Minor deviations, 17 Material discrepancies, and 0 Not reproducible. Software-level and scoring differences between anchor and recode (53 non-exact machine-tolerance comparisons) are fully accounted for in `results/tier2/T2-01.json` and `analysis/04_tier2/concordance_causes.yaml` (`unattributed = 0`).  
**Audit agreement:** Every cell label, leg label, and claim label computed by `scripts/verdict_engine.py verdicts` (`results/verdicts.json`) agrees exactly with the hand recomputation in `review/step4_code_audit.md`.

---

## Scorecard

| Claim | Axis C Label | Core Check(s) | Separate Check(s) | Axis A (`paper_vs_anchor`, computable) |
|---|---|---|---|---|
| **C1:** Both disadvantaged and advantaged workers put in less effort than control | **Qualified** | `T1-01-C1`: `holds` | `T1-03-C1`: `holds`; `T1-07-C1`: `holds`; `T1-08-C1`: `weakened_uncertain` | 36/39 Exact, 0 Minor, 3 Material |
| **C2:** Effort reduction is larger for disadvantaged than for advantaged workers | **Qualified** | `T1-01-C2`: `holds` | `T1-03-C2`: `holds`; `T1-07-C2`: `holds`; `T1-08-C2`: `weakened_uncertain` | 2/6 Exact, 2 Minor, 2 Material |
| **C3:** Effects are mediated by the perceived effort–reward slope | **Qualified** | `T1-02-C3`: `holds` | `T1-04-C3`: `holds`; `T1-05-C3`: `holds`; `T1-06-C3`: `holds` | 50/56 Exact, 4 Minor, 2 Material |
| **C4:** Managers judge the harder-working group more competent and deserving (self-fulfilling prophecy) | **Untested** | None | None | 33/35 Exact, 0 Minor, 2 Material (+ 3 unavailable source records) |

All directional checks are compared on a common two-sided 95% confidence interval threshold and evaluated against the locked descriptive benchmark `delta = 0.5 * |anchor|` ("half the rerun anchor estimate in this sample", not a substantive smallest effect of interest). No claim can read `Robust` because each carries unresolved threats that the released data cannot test.

---

## Claim-by-Claim Verdicts

### C1: Disadvantaged and advantaged workers put in less effort than control workers

- **Label:** **Qualified** (`availability: open`, `basis: computed`).
- **Scope:** Withstood 1 of 1 core check: between-study variation and small-k uncertainty ignored by the common-effect mini meta-analysis (`T1-01-C1`). Not testable here: exclusion reasons are unreleased so neither the analytic sample nor the all-rows sample is the randomised sample; 79 rows repeat another row in full without a participant key; the control screen promises the promotion to the highest contributor while both preference screens introduce managerial discretion to override performance and display a "Favored" star, bundling category favouritism with loss of a guaranteed performance rule. Effect size was judged against a fraction of this sample's own estimate, which is descriptive.
- **Takeaway:** In the analytic sample of five online experiments, both disadvantaged and advantaged workers put in less effort than control workers under a manager with a stated category preference, and both pooled contrasts remain negative under heterogeneity-adjusted small-k `t` inference.
- **Original vs alternative estimates (common 95% CI threshold, negative direction except `T1-07` positive):**

| Specification (role / blinding) | Contrast | Original / Rerun Anchor [95% CI] | Alternative [95% CI] | Descriptive `delta` | Cell Label |
|---|---|---|---|---|---|
| Printed paper (p. 4) | `dis_ctrl` | `-0.49 [-0.64, -0.34]`, `P < 0.001` | — | — | — |
| Printed paper (p. 4) | `adv_ctrl` | `-0.23 [-0.38, -0.08]`, `P = 0.003` | — | — | — |
| **`T1-01`** Knapp–Hartung `t_4` (core, outcome-blind) | `dis_ctrl` | `-0.489 [-0.640, -0.338]` | `-0.489 [-0.782, -0.196]`, `p = 0.0098` | `0.245` | `holds` |
| **`T1-01`** Knapp–Hartung `t_4` (core, outcome-blind) | `adv_ctrl` | `-0.226 [-0.375, -0.077]` | `-0.226 [-0.437, -0.015]`, `p = 0.0413` | `0.113` | `holds` |
| `T1-03` Restore excluded workers, `n = 1,183` (separate, prior-informed) | `dis_ctrl` | `-0.489 [-0.640, -0.338]` | `-0.471 [-0.613, -0.329]`, `p < 0.001` | `0.245` | `holds` |
| `T1-03` Restore excluded workers, `n = 1,183` (separate, prior-informed) | `adv_ctrl` | `-0.226 [-0.375, -0.077]` | `-0.249 [-0.389, -0.108]`, `p < 0.001` | `0.113` | `holds` |
| `T1-07` Probability of superiority `A - 0.5` (separate, prior-informed) | `dis_ctrl` | `+0.135 [+0.095, +0.175]` (mapped) | `+0.136 [+0.095, +0.177]`, `p < 0.001` | `0.068` | `holds` |
| `T1-07` Probability of superiority `A - 0.5` (separate, prior-informed) | `adv_ctrl` | `+0.063 [+0.022, +0.105]` (mapped) | `+0.068 [+0.025, +0.111]`, `p = 0.0018` | `0.032` | `holds` |
| `T1-08` Correct searches `score`, Studies 3–5, `n = 844` (separate, outcome-blind) | `dis_ctrl` | `-0.309 [-0.471, -0.146]` (rebuilt attempts) | `-0.252 [-0.415, -0.089]`, `p = 0.0025` | `0.154` | `holds` |
| `T1-08` Correct searches `score`, Studies 3–5, `n = 844` (separate, outcome-blind) | `adv_ctrl` | `-0.151 [-0.314, +0.012]` (rebuilt attempts) | `-0.116 [-0.280, +0.047]`, `p = 0.163` | `0.075` | `weakened_uncertain` |

- **Additional reported estimates:** REML random-effects with `knha` (`T1-01`) gives `dis_ctrl = -0.558 [-0.888, -0.228]` (`tau2 = 0.033`, `I2 = 47.5%`, 95% prediction interval `[-1.158, +0.042]`) and `adv_ctrl = -0.226 [-0.376, -0.076]` (`tau2 = 0`, `I2 = 0%`). Studies 3–5 alone under Anchor M give `dis_ctrl = -0.401 [-0.567, -0.235]` and `adv_ctrl = -0.195 [-0.360, -0.030]`. Under `T1-07` with Knapp–Hartung `t_4`, `A` stays above `0.5` for both contrasts (`dis_ctrl = 0.636 [0.554, 0.718]`, `p = 0.010`; `adv_ctrl = 0.568 [0.507, 0.628]`, `p = 0.036`). Under `T1-03`, strict rank ordering `control > advantaged > disadvantaged` (SC3) holds in all 5 studies both before and after restoring exclusions, and no within-study 2×3 Fisher exact test of exclusion rates rejects (`p >= 0.124`). Under `T1-08`, negative-binomial models with study fixed effects show the same pattern (`score`: `dis_ctrl = -0.195 [-0.326, -0.065]`, `p = 0.0033`; `adv_ctrl = -0.087 [-0.217, +0.043]`, `p = 0.188`).
- **Axis A & authors' caveats:** 36/39 computable targets match Exact; the 3 Material discrepancies are one-row counting discrepancies (`tab1_s1_n_total`: 101 vs 102 released; `fig2_s1_n`: 102 vs 101 fitted; `fig2_meta_n`: 1,042 vs 1,041 fitted) caused by one analytic-flagged Study 1 row with missing condition and effort. The authors already note limited power for the advantaged contrast in single studies (pp. 4, 6–7), sensitivity of raw/negative-binomial single-study models (p. 4), and arbitrary one-shot discrimination (p. 6); this study adds formal small-k heterogeneity inference, transformation-invariant rank pooling, and the omitted preregistered `score` outcome.
- **Files used:** `results/repro_anchor.json`, `results/repro_recode.json`, `results/concordance.json`, `results/tier1/T1-01.json`, `results/tier1/T1-03.json`, `results/tier1/T1-07.json`, `results/tier1/T1-08.json`, `results/tier2/T2-01.json`, `results/verdicts.json`.

---

### C2: The effort reduction is larger for disadvantaged than for advantaged workers

- **Label:** **Qualified** (`availability: open`, `basis: computed`).
- **Scope:** Withstood 1 of 1 core check: between-study variation and small-k uncertainty ignored by the common-effect mini meta-analysis (`T1-01-C2`). Not testable here: unreleased exclusion reasons (neither sample is the randomised sample); 79 full-row repeats without a participant key. Effect size was judged against a fraction of this sample's own estimate, which is descriptive.
- **Takeaway:** Across the five experiments, disadvantaged workers reduced effort more than advantaged workers, and the pooled disadvantaged-minus-advantaged contrast remains negative under heterogeneity-adjusted small-k `t` inference.
- **Original vs alternative estimates (common 95% CI threshold, negative direction except `T1-07` positive):**

| Specification (role / blinding) | Original / Rerun Anchor [95% CI] | Alternative [95% CI] | Descriptive `delta` | Cell Label |
|---|---|---|---|---|
| Printed main text (p. 4) / SI Table 8 | `-0.25 [-0.43, -0.12]`, `P < 0.001` (SI Table 8: `-.27`) | — | — | — |
| **`T1-01`** Knapp–Hartung `t_4` (core, outcome-blind) | `-0.274 [-0.425, -0.123]` | `-0.274 [-0.487, -0.060]`, `p = 0.0235` | `0.137` | `holds` |
| `T1-03` Restore excluded workers, `n = 1,183` (separate, prior-informed) | `-0.274 [-0.425, -0.123]` | `-0.231 [-0.371, -0.091]`, `p = 0.0013` | `0.137` | `holds` |
| `T1-07` Probability of superiority `A - 0.5` (separate, prior-informed) | `+0.077 [+0.035, +0.118]` (mapped) | `+0.070 [+0.027, +0.113]`, `p = 0.0014` | `0.038` | `holds` |
| `T1-08` Correct searches `score`, Studies 3–5, `n = 844` (separate, outcome-blind) | `-0.158 [-0.323, +0.007]` (rebuilt attempts) | `-0.135 [-0.301, +0.030]`, `p = 0.109` | `0.079` | `weakened_uncertain` |

- **Additional reported estimates:** REML random-effects with `knha` (`T1-01`) gives `-0.274 [-0.445, -0.103]` (`tau2 = 0`, `I2 = 0%`). Studies 3–5 alone under Anchor M give `-0.215 [-0.382, -0.047]`. Under `T1-07` with Knapp–Hartung `t_4`, `A = 0.570 [0.509, 0.630]`, `p = 0.033`. In `T1-08`, disadvantaged workers' slightly higher accuracy in Studies 4 and 5 (`72.1%` vs `72.1%` in S4, `73.3%` vs `69.0%` in S5) attenuates the Studies 3–5 output gap slightly relative to raw attempts (NB with study FE: `-0.108 [-0.241, +0.025]`, `p = 0.111`).
- **Axis A:** 2/6 computable targets match Exact; 2 Minor deviations (`p4_meta_dis_adv_ci_lo`: printed `-0.43` vs workbook/anchor `-0.4246`; `p5_disc_dis_d_approx`: `0.50` vs `0.4892`) and 2 Material discrepancies (`p4_meta_dis_adv_d`: main text `-0.25` vs workbook/SI Table 8 `-0.2739`; `p5_disc_adv_d_approx`: Discussion `0.30` vs `0.2260`). All four remain unresolved as reporting discrepancies without affecting the sign or direction.
- **Files used:** `results/repro_anchor.json`, `results/repro_recode.json`, `results/concordance.json`, `results/tier1/T1-01.json`, `results/tier1/T1-03.json`, `results/tier1/T1-07.json`, `results/tier1/T1-08.json`, `results/verdicts.json`.

---

### C3: Effort reductions are mediated by the perceived effort–reward slope

- **Label:** **Qualified** (`availability: open`, `basis: computed`).
- **Scope:** Withstood 1 of 1 core check: one mediator-to-effort slope imposed across conditions although control slopes sit near the ceiling (`T1-02-C3`). Not testable here: the effort–reward slope was measured, not randomised, and mediation was not preregistered (no adjustment on released fields identifies the mediator–effort path, and `T1-06` reports a sensitivity value only); no measure of stress, negative affect, guilt, or inequity aversion exists to attribute the unmediated remainder; a rating step is a hypothetical rank change or two-token increment with no mapping to a worker's actual marginal effort return; exclusion reasons are unreleased. Effect size was judged against a fraction of this sample's own estimate, which is descriptive.
- **Takeaway:** In the pooled Studies 2 to 5 mediation models, the perceived effort–reward slope accounts for a negative indirect association between both biased-manager conditions and standardised effort, and both total natural indirect effects remain negative when the mediator slope is allowed to vary by condition.
- **Original vs alternative estimates (common 95% CI threshold, negative direction):**

| Specification (role / blinding) | Cell | Original / Rerun Anchor [95% CI] | Alternative [95% CI] | Descriptive `delta` | Cell Label |
|---|---|---|---|---|---|
| Printed SI Table 15 (`khb` log) | `adv` / `dis` diff | `-0.15` (SE `0.03`, `p < .001`) / `-0.19` (SE `0.04`, `p < .001`) | — | — | — |
| **`T1-02`** `cond × M` TNIE, `n = 939` (core, outcome-blind) | `adv_tnie` | `-0.147 [-0.210, -0.084]` | `-0.191 [-0.297, -0.084]`, `p < 0.001` | `0.074` | `holds` |
| **`T1-02`** `cond × M` TNIE, `n = 939` (core, outcome-blind) | `dis_tnie` | `-0.194 [-0.274, -0.114]` | `-0.213 [-0.347, -0.079]`, `p = 0.0018` | `0.097` | `holds` |
| `T1-04` Direct-effect contrast `F_dis - F_adv` (separate, correction, outcome-blind) | `direct_difference` | `-0.210 [-0.367, -0.053]` (normal) | `-0.210 [-0.367, -0.053]` (`t_935`, `p = 0.0089`) | `0.105` | `holds` |
| `T1-05` Interior-range slope, bridge `n = 934` (separate, outcome-blind) | `adv_interior` | `-0.146 [-0.207, -0.084]` (rebuilt full) | `-0.186 [-0.268, -0.104]`, `p < 0.001` | `0.073` | `holds` |
| `T1-05` Interior-range slope, bridge `n = 934` (separate, outcome-blind) | `dis_interior` | `-0.193 [-0.271, -0.115]` (rebuilt full) | `-0.218 [-0.314, -0.123]`, `p < 0.001` | `0.096` | `holds` |
| `T1-06` Slope given reward level `L`, `n = 939` (separate, outcome-blind) | `adv_slope_given_level` | `-0.142 [-0.204, -0.081]` (rebuilt) | `-0.143 [-0.204, -0.081]`, `p < 0.001` | `0.071` | `holds` |
| `T1-06` Slope given reward level `L`, `n = 939` (separate, outcome-blind) | `dis_slope_given_level` | `-0.189 [-0.268, -0.110]` (rebuilt) | `-0.190 [-0.268, -0.111]`, `p < 0.001` | `0.095` | `holds` |

- **Additional reported and retrospective Tier 2 evidence:**
  - In `T1-02`, the 2-df `cond:M` interaction test is non-significant (`F(2, 933) = 1.032`, `p = 0.357`), both arms preserve the decoupling sign pattern (`a_t < 0`, `b + theta_t > 0`), stratified bootstrap 95% CIs agree (`adv: [-0.305, -0.083]`; `dis: [-0.364, -0.071]`), and the Studies 3–5 subset (`n = 843`) remains negative (`adv: -0.158 [-0.273, -0.044]`; `dis: -0.218 [-0.365, -0.070]`).
  - In `T1-04`, the preferred direct test confirms a larger negative direct effect for disadvantaged than advantaged (`-0.210`, `p = 0.0089`), as well as a smaller but significant difference in indirect effects (`-0.047 [-0.078, -0.015]`, `p = 0.0034`). However, Fieller 95% intervals for the mediated shares are wide and both overlap 50% (`adv: [34.0%, 320.9%]`; `dis: [22.7%, 75.2%]`), so the prose reading that advantage works "mostly" through decoupling is uncertain in these data.
  - In `T1-05`, per-step OLS contrasts on Studies 3–5 show why the interior slope (`lower -> higher`) yields *larger* indirect effects than the full-range slope: the massive decoupling occurs in the interior steps (`same -> higher`: `-28.2` adv, `-25.8` dis), while the two saturated endpoint steps (`muchlower -> lower` and `higher -> muchhigher`) shift in the opposite positive direction.
  - In `T1-06`, reward-level indirect effects are near zero (`adv: +0.013 [-0.056, +0.081]`, `p = 0.713`; `dis: -0.013 [-0.080, +0.055]`, `p = 0.713`), and residual correlation `rho* = 0.160` (`0.161` on shipped fields) is sufficient to set both linear indirect effects to zero under unobserved confounding.
  - *Found after registration (`T2-03`):* Deleting the single incomplete Study 5 control record with stored slope `32.5` (`row_id = 1041`, above the complete-profile maximum of 25) leaves both common-slope (`adv: -0.148 [-0.211, -0.085]`; `dis: -0.195 [-0.275, -0.115]`) and interaction (`adv: -0.190 [-0.295, -0.084]`; `dis: -0.212 [-0.346, -0.079]`) indirect effects virtually unchanged (`n = 938`).
- **Axis A & authors' caveats:** 50/56 computable targets match Exact; 2 Material discrepancies are sample/d.f. reporting mismatches (`fig3_n`: printed `844` vs fitted `939`; `p4_med_s35_slope_df`: printed `936` vs fitted `841`), and 4 Minor deviations (`p3_s35_slope_ctrl_mean`, `p4_med_s2_slope_beta`, `fig3_adv_full_p`, `stab15_log_dis_full_se`) remain unresolved. The authors disclose that mediation was not preregistered (SI p. 41 [40]) and hedge the stress interpretation ("may", p. 4); this study adds interaction, interior-slope, level-confounder, Fieller-interval, and `rho*` sensitivity analyses.
- **Files used:** `results/repro_anchor.json`, `results/repro_recode.json`, `results/concordance.json`, `results/tier1/T1-02.json`, `results/tier1/T1-04.json`, `results/tier1/T1-05.json`, `results/tier1/T1-06.json`, `results/tier2/T2-01.json`, `results/tier2/T2-03.json`, `results/verdicts.json`.

---

### C4: Managers judge the harder-working category more competent and deserving (self-fulfilling prophecy)

- **Label:** **Untested** (`availability: partial`, `basis: computed`).
- **Scope:** No eligible check tested this claim: no check passes the flip test because the testable choices in the released manager file (single-sample t-tests on bounded items, two missing competence items, multiplicity, colour label) cannot plausibly reverse means of `1.08` to `1.69` with `n = 107`, and the threats that could change the claim (no equal-effort or explained-gap comparison arm, unmeasured prior attitudes, 12 unreleased excluded managers, unobserved downstream feedback loop) cannot be tested from the released records.
- **Takeaway:** In the released analytic sample of Study 6, managers told that one arbitrary colour group worked harder rated that group above the scale midpoint on warmth, competence, and hiring, work-with, and promotion preferences, but the headline claims of no prior discriminatory attitudes and a demonstrated self-fulfilling prophecy could not be tested from the released design and data.
- **Original vs reproduced estimates (`n = 107`, `df = 106`, two-sided 95% t-CI, scale `-3` to `+3`):**

| Outcome | Printed (p. 5 / SI Table 25) | Translated Anchor [95% CI] | Independent Recode [95% CI] |
|---|---|---|---|
| Warmth (`warmth_cent`) | `0.43 [0.26, 0.59]`, `P < 0.001` | `0.427 [0.260, 0.594]`, `p = 1.67e-6` | `0.427 [0.260, 0.594]` |
| Competence (`comp_cent`) | `1.08 [0.90, 1.25]`, `P < 0.001` | `1.075 [0.904, 1.246]`, `p = 1.76e-22` | `1.075 [0.904, 1.246]` |
| Work with (`prefer_cent`) | `1.42 [1.19, 1.65]`, `P < 0.001` | `1.421 [1.188, 1.653]`, `p = 1.03e-21` | `1.421 [1.188, 1.653]` |
| Hire (`hire_cent`) | `1.67 [1.46, 1.88]`, `P < 0.001` | `1.673 [1.463, 1.883]`, `p = 1.42e-29` | `1.673 [1.463, 1.883]` |
| Promote/bonus (`promote_bonus_cent`) | `1.69 [1.49, 1.90]`, `P < 0.001` | `1.692 [1.487, 1.896]`, `p = 7.94e-31` | `1.692 [1.487, 1.896]` |
| Work outcomes composite | `1.60` (SE `0.10`), `P < 0.001` | `1.595` (SE `0.097`), `p = 4.42e-31` | `1.595` (SE `0.097`) |
| Study 4 stimulus gap (pp. 5, 8) | `12%` | `10.59%` (raw mean ratio) | `10.59%` (raw mean ratio) |

- **Retrospective Tier 2 diagnostic (`T2-02`, found after registration):** Neither the Study 4 analytic arithmetic mean ratio (`10.59%`, 95% CI `[-12.52%, +39.82%]`) nor the geometric mean ratio (`24.03%`, 95% CI `[-6.02%, +63.70%]`) reproduces the `12%` stimulus figure cited on pp. 5 and 8 (`gap_status: unresolved`). Separately, in SI Table 9a (Study 4), recomputed Poisson SEs (`0.044, 0.046`) and NB2 SEs (`0.108, 0.109`) match the opposite columns while each model's Wald `p`-values match its own column.
- **Axis A & authors' caveats:** 33/35 computable targets match Exact; the 2 Material discrepancies are `p5_s6_stim_pct` and `p8_s6_stim_pct` (`12%` vs `10.59%`), and 3 targets (`p1_n_managers`, `tab1_s6_n_total`, `p8_s6_n_total` = `119`) are unavailable source records because the 12 excluded managers were omitted from the release. The authors note that Study 6 managers received limited information about two simplified groups (p. 6); they do not qualify the abstract's "who did not have a priori discriminatory attitudes" or "demonstrated the basic causal process through which discrimination can be self-fulfilling" (pp. 1, 6).
- **Files used:** `results/repro_anchor.json`, `results/repro_recode.json`, `results/concordance.json`, `results/tier2/T2-02.json`, `intake/rights.md`, `results/verdicts.json`.

---

## Axis B: Judgements on Contested Original Choices

Positions rest strictly on method and design (`review/judgements.json`); none changed from the plan's provisional positions.

| ID | Original Choice | Alternative | Claims | Position | Basis |
|---|---|---|---|---|---|
| **B1** | Common-effect mini meta-analysis (`z`) across 5 heterogeneous studies | Truncated Knapp–Hartung `t_4` | C1, C2 | **Equally defensible** | Valid conditional inference (Goh et al. 2016) with no internal variance error; no consensus at `k = 5`. |
| **B2** | KHB mediation with one mediator slope across arms | Outcome model with `cond × M` interaction | C3 | **Equally defensible** | Interaction is recommended when a ceiling exists (Valeri & VanderWeele 2013), while common-slope OLS is valid and efficient if absent. |
| **B3** | Composite exclusion flag including manipulation/suspicion checks | All assigned workers with observed effort | C1–C3 | **Equally defensible** | Mixes pre-assignment screens and post-assignment exclusions; check-level reasons are unreleased. |
| **B4** | Reading differential mediation from significant vs non-significant direct effects and uncalibrated percentages | Direct contrast `F_dis - F_adv` + Fieller intervals | C3 | **Inferior** | Difference-in-significance logic and uncalibrated ratio percentages are weaker than a direct contrast and Fieller intervals (Gelman & Stern 2006). |
| **B5** | Endpoint difference per step (average of adjacent differences) | Interior-range slope omitting saturated endpoints | C3 | **Equally defensible** | Stored slope matches the stated available-adjacent-difference formula to float precision; choice reflects construct scope. |
| **B6** | Single-mediator model omitting co-manipulated reward level | Entering reward level beside slope | C3 | **Equally defensible** | Both mediators were measured concurrently without separate manipulation; neither identifies path-specific causal effects. |
| **B7** | Post-review log-OLS supported by cross-scale AIC/BIC | Raw counts, count models, or rank probability of superiority | C1, C2 | **Equally defensible** | Scale choice has no decisive winner; however, cross-scale AIC/BIC without a Jacobian correction is invalid as a selection ground. |
| **B8** | Reporting attempts and omitting preregistered `score` | Correct searches (`score`) in Studies 3–5 | C1, C2 | **Equally defensible** | Attempts directly operationalise effort; `score` captures productive output. |

---

## Findings Ranked by How Much They Should Change a Reader's Belief

1. **Confirmation — Pooled worker effort reductions (C1, C2) survive small-k heterogeneity inference, restored exclusions, and rank-based pooling (`T1-01`, `T1-03`, `T1-07`).** Across all five studies, disadvantaged vs control (`d = -0.49`, KH `t_4` CI `[-0.78, -0.20]`), advantaged vs control (`d = -0.23`, KH `t_4` CI `[-0.44, -0.01]`), and disadvantaged vs advantaged (`d = -0.27`, KH `t_4` CI `[-0.49, -0.06]`) all stay negative and exclude zero. Restoring all 142 excluded assigned workers (`n = 1,183`) and switching to the transformation-invariant probability of superiority (`A = 0.636`, `0.568`, `0.570`, all `p <= 0.0018` under equal-effects `z` and `p <= 0.036` under KH `t_4`) preserve all three contrasts and the strict per-study rank order.
2. **Confirmation — Perceived effort–reward decoupling mediation (C3) survives interaction, interior-slope, reward-level, and outlier checks (`T1-02`, `T1-05`, `T1-06`, `T2-03`).** Allowing arm-specific mediator slopes actually strengthens the point estimates (`adv TNIE = -0.191 [-0.297, -0.084]`; `dis TNIE = -0.213 [-0.347, -0.079]`), dropping the saturated endpoints strengthens them further (`-0.186` and `-0.218`, because the decoupling concentrates in the `lower -> same -> higher` interior), controlling for co-manipulated reward level leaves the slope indirect effects intact (`-0.143` and `-0.190`; level indirect effects `±0.013`, `p = 0.713`), and deleting the out-of-range `32.5` incomplete profile (`T2-03`, retrospective) changes estimates by `<= 0.001`.
3. **Qualification — Unidentified mediator causality (`rho* = 0.160`) and wide Fieller intervals temper C3's mechanistic claims (`T1-06`, `T1-04`).** Because the effort–reward slope was measured rather than randomised and not preregistered, a modest unobserved residual correlation of `rho* = 0.160` between mediator and effort is enough to reduce both linear indirect effects to zero. While the preferred direct-effect contrast (`T1-04`) confirms a larger unmediated remainder for disadvantaged than advantaged workers (`-0.210`, `p = 0.0089`), Fieller 95% intervals for the mediated shares (`adv: [34.0%, 320.9%]`; `dis: [22.7%, 75.2%]`) both overlap 50%, leaving the "mostly decoupling" vs "just over half stress/affect" contrast uncalibrated—and stress was never measured.
4. **Qualification — Unresolved experimental scope limits cap C1–C2 and leave C4's self-fulfilling prophecy untested.** For C1, every preference screen bundles category favouritism with explicit managerial discretion to override performance (unlike the guaranteed-winner control screen). Across C1–C3, unreleased exclusion reasons and 79 duplicate rows in Studies 1–2 cannot be resolved. For C4, Study 6 confirms strong midpoint-above-zero ratings in `n = 107` retained managers (`0.43` to `1.69`, all `p < 1e-5`), but lacks a no-gap control arm, prior-attitude measure, the 12 excluded managers, and any downstream behavioural feedback loop.
5. **Qualification — Replacing attempts with preregistered correct searches (`score`) in Studies 3–5 leaves the two smaller contrasts imprecise (`T1-08`).** On productive output (`n = 844`), disadvantaged vs control remains clearly negative (`-0.252 [-0.415, -0.089]`, `p = 0.0025`), while advantaged vs control (`-0.116 [-0.280, +0.047]`, `p = 0.163`) and disadvantaged vs advantaged (`-0.135 [-0.301, +0.030]`, `p = 0.109`) weaken slightly and include zero—consistent with disadvantaged workers' modestly higher per-attempt accuracy in Studies 4 and 5 and with the already-imprecise Studies 3–5 raw-attempt anchor (`p = 0.070` and `0.061`).
6. **Reporting and transparency discrepancies without sign reversals (Axis A, `T2-01`, `T2-02`, retrospective).** Core empirical directions reproduce cleanly in R translation (121/136 computable targets Exact), but multiple reporting discrepancies exist: main-text `d = -0.25` (CI `[-0.43, -0.12]`) vs workbook/SI Table 8 `-0.27` (`[-0.42, -0.12]`); Fig. 3 `N = 844` vs fitted `939` and Studies 3–5 slope `df = 936` vs fitted `841`; Study 6's `12%` stimulus not recovered by Study 4 arithmetic (`10.59%`) or geometric (`24.03%`) ratios; and Study 4 SI Table 9a Poisson and NB2 SEs matching each other's columns while keeping their own Wald `p`-values.
