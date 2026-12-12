# Proposal Memo: Heiserman & Simpson (2023)

## Part 1: Three-Level Threat Scan (Pre-Narrowing)

Below are 15 candidate threats identified across all four focal claims (C1–C4) and consequential secondary claims (SC2, SC4), organized by the three levels of the audit chain (`claim -> estimand/construct -> identifying/design assumptions -> statistical/measurement assumptions -> code decisions`). All three levels contain testable consequential threats in this study.

### Level 1: Data Processing

**T1 (Level 1 — C1, C2, C3): Post-treatment manipulation-check and suspicion exclusions.**
The analytic sample excludes 142 of 1,184 workers (12.0% overall; 15.7% in Study 4 and 14.4% in Study 5; `dossier/schema_summary.md`, lines 28–34) for failing attention, bot, comprehension, or *manipulation* checks, or for indicating *suspicion of the experimental treatment* (paper p. 7; Reporting Summary p. 11). Conditioning on post-treatment manipulation and suspicion checks risks collider bias even when overall exclusion rates do not differ significantly across arms, and check-specific flags are unreleased; per `intake/prior_knowledge.md`, including all excluded worker records was already examined externally (`prior_informed`) and left the broad pooled OLS pattern intact.

**T2 (Level 1 — C3): Telescoping endpoint construction, ceiling compression, and out-of-bounds value in `performance_slope`.**
The mediator averages adjacent differences across six token levels (Study 2) or five relative-performance levels (Studies 3–5; paper p. 7), which algebraically telescopes to `(Y_max - Y_min) / K`, discarding all interior ratings (`lower`, `same`, `higher`) where Fig. 1 shows the steepest marginal payoff. Consequently, 55.3% of Study 2 (`s2_performance_slope`) and 25.4% of Studies 3–5 (`performance_slope`) hit the exact ceiling, and one row contains an impossible value of `32.5` outside `[-25, 25]` (`dossier/schema_summary.md`, lines 58, 67, 172).

**T3 (Level 1 — C1, C2): Bounded discrete real-effort distribution (`numbersearches` in `[1, 30]`) and post-hoc log transformation.**
In Studies 3–5, `numbersearches` is left-truncated at 1 (4.2% at floor) and right-censored at 30 (4.3% at ceiling; `dossier/schema_summary.md`, line 73; SI p. 34 [33]). Replacing preregistered untransformed OLS/Poisson (SI Table 18, p. 29 [28]) with post-hoc `ln_numbersearches` shifts the estimand from arithmetic means to geometric means, disproportionately up-weighting the left tail and altering statistical significance for the two smaller pooled real-effort contrasts (SI Table 21, p. 35 [34]).

**T4 (Level 1 — C4): Unreleased Study 6 exclusions, non-current managers, and bounded/skewed rating distributions.**
Twelve of 119 recruited Study 6 participants were excluded without released records (untestable; `dossier/schema_summary.md`, line 203), 10.3% of the 107 retained respondents are not currently managing (`manage == 0`, line 153), and personnel items exhibit 22.4%–28.0% ceiling clustering at `+3` while `warmth_cent` is right-skewed (`skew = 1.02`, with a large mass at `0` in Fig. 4; lines 122–136). The testable non-manager and distributional threats are unlikely to flip C4's headline competence and workplace-advancement effects ($d = 1.18\text{–}1.60$), though median warmth may be much smaller than its mean.

**T5 (Level 1 — C1): Missing-condition analytic record in Study 1 and 79 identical full-row repetitions.**
One Study 1 row flagged `sample == 1` has missing `cond` (producing the printed $N = 101$ vs. $102$ and $1,041$ vs. $1,042$ discrepancies; `dossier/schema_summary.md`, lines 36–37; `intake/claims.md`, line 110), and 79 rows duplicate all released fields without participant IDs (`dossier/schema_summary.md`, lines 38–40, 175). The single missing-`cond` record is dropped by regression automatically (unlikely to affect estimates), and true duplicate participation is untestable without participant keys.

### Level 2: Analytical Good Practice

**T6 (Level 2 — C1, C2): Fixed-effect mini meta-analysis ignoring between-study heterogeneity and small-$k$ uncertainty.**
Headline tests for C1 and C2 pool Studies 1–5 using Goh, Hall & Rosenthal's (2016) fixed-effect mini meta-analysis spreadsheet (paper pp. 4, 8; SI Table 8, p. 15 [14]), which assumes a single identical population effect ($\tau^2 = 0$) and normal ($z$) confidence intervals across five studies that intentionally vary task paradigm, population, incentives, and workplace size. Observed study-level effects vary markedly (Disadvantage vs. Control $d = -0.94$ to $-0.34$; Disadvantage vs. Advantage $d = -0.56$ to $-0.20$), rendering fixed-effect normal CIs anticonservative.

**T7 (Level 2 — C1, C2): Invalid unadjusted AIC/BIC comparison across transformed outcomes and count-model attenuation.**
SI Section 7.1.2 (Table S20, p. 33 [32]) justifies preferring `ln_numbersearches` OLS (`AIC = 2113.57`) over raw OLS (`5933.69`) and Negative Binomial (`5659.78`) without adding the log-transformation Jacobian ($+2 \sum \ln Y_i \approx +3579$, which raises the Log-Normal AIC to $\approx 5692$, worse than Negative Binomial). Under pooled Negative Binomial on Studies 3–5 (noted as `prior_informed` in `intake/prior_knowledge.md`), Advantage vs. Control ($p = .092$) and Disadvantage vs. Advantage ($p = .052$) weaken (SI Table 21, p. 35 [34]).

**T8 (Level 2 — C1, C2, C3): Degenerate study random intercepts on within-study standardized outcomes and residual-df inference with $k = 3$ clusters.**
In `replication code.do` (lines 151, 170, 189, 279–284), `mixed z_ln_effort ... || study:` adds a random intercept for `study` to variables already standardized to mean 0 within each study, absorbing near-zero variance while constraining condition and mediator slopes to be constant across studies. Likewise, `mixed bonus_chance` and `mixed performance_slope` (lines 8–12, 258, 266) use residual degrees of freedom ($df \approx 840$) across only three study clusters.

**T9 (Level 2 — C1, C2): Unreported Bonferroni adjustments despite `pwcompare, mcompare(bonferroni)` in code.**
`replication code.do` (lines 137–190) specifies Bonferroni-adjusted pairwise contrasts across the three arms for Table S8, yet SI Table 8 and Fig. 2 report unadjusted $p$-values (e.g., Study 4 Advantage vs. Control $p = .046$ and Study 5 Disadvantage vs. Advantage $p = .049$ would exceed $.05$ under Bonferroni). While this affects per-study claims, pooled meta-analytic $p$-values ($\le .003$) would still survive a $\times 3$ adjustment, so multiplicity alone would not flip C1 or C2.

**T10 (Level 2 — SC2): Unweighted homoskedastic regression on a heterogeneous-denominator proportion (`percent`) and unsubstantiated quality-absence claim.**
`replication code.do` (lines 246–250) models `percent = score / numbersearches` (15.2% ceiling at 1.0; `dossier/schema_summary.md`, line 72) via unweighted OLS/LMM even though participant denominators vary 30-fold (`1` to `30`), and SC2 infers no effect of discrimination on work quality solely from non-significant pooled $p$-values (`.145` to `.490`; SI Table 12, p. 22 [21]) without testing equivalence.

### Level 3: Alignment of Test and Theory

**T11 (Level 3 — C3): Unidentified causal mediation from omitted exposure–mediator interaction (`cond × z_slope`) and cross-paradigm slope pooling.**
The KHB regression (`replication code.do`, line 271: `khb reg z_ln_effort i.cond || z_slope if sample==1`) enforces a single uniform mediator-to-outcome slope across Control, Advantage, and Disadvantage despite opposite ceiling/floor mechanics across arms (Fig. 1, p. 4), and pools Study 2 stated effort ($\beta = 0.40$, p. 4) with Studies 3–5 real effort ($\beta = 0.18$, p. 4) without study interactions (while mislabeling Fig. 3 as $N = 844$). Violating $T \times M$ homogeneity biases natural indirect effects and proportion mediated.

**T12 (Level 3 — C3): Omitted co-manipulated competing mediator (`bonus_chance` / `s2_tokens_mean`) and unmeasured $M \to Y$ confounding (sequential ignorability).**
Because the manipulation shifts overall expected bonus likelihood strongly in opposite directions (+15.2 pp Advantage, −14.2 pp Disadvantage; paper p. 3) on bounded scales, overall reward level mechanically compresses `performance_slope` and may directly alter motivation (complacency vs. discouragement), confounding the claimed coupling pathway. Moreover, `z_slope` is measured rather than randomized (`intake/claims.md`, line 57), so even modest unmeasured confounding ($\rho$) by trait conscientiousness or attentiveness can nullify the indirect effect.

**T13 (Level 3 — C1, C2): Stated-effort vs. real-effort construct conflation and omission of preregistered productive output (`score`).**
Studies 1–2 operationalize "work effort" as a financial token-allocation transfer rather than labor and yield effects roughly twice as large as real-effort Studies 3–5 (SI Table 8, p. 15 [14]). Within Studies 3–5, `# Correct` (`score`) directly measures productive output benefiting the organization (paper pp. 3, 7) and was preregistered in Studies 4–5 (SI Table 18, p. 29 [28]), yet was omitted from all reported tables even though Disadvantaged participants had slightly higher accuracy in Studies 4–5 (SI Table 12, p. 22 [21]), which directly offsets their lower attempt counts.

**T14 (Level 3 — SC4, C1–C3): Unsubstantiated absence claim for Study 5 majority/minority moderation and untested experimental re-coupling of `performance_slope`.**
In Study 5 ($N = 518$), numerical majority status (`s5_majority`) was preregistered to re-couple effort and reward for advantaged workers (SI p. 37 [36]) and cut reward-expectation shifts in half (SI Table 22, p. 38 [37]). Yet the authors concluded that category size "did not affect work effort" (SC4, paper p. 3) and collapsed Study 5 into 3 arms based solely on non-significant interaction $p$-values (`.983`, `.364`; SI Table 23, p. 40 [39]) whose wide SEs ($\approx 0.21\text{–}0.22$ SD) cannot rule out 50%–100% attenuation, and `replication code.do` never tests whether `s5_majority` shifted `performance_slope` (`prior_informed` regarding the collapsing of Study 5's design per `intake/prior_knowledge.md`).

**T15 (Level 3 — C4): Uncontrolled single-group vignette, demand characteristics, unverified no-prior-bias premise, and noisy 12% stimulus in Study 6.**
Study 6 (paper pp. 5, 8) uses a single-group vignette with no control arm, provides only a single unqualified group difference ("12% more work," taken from a non-significant Study 4 contrast: $p = .396$ raw OLS, $p = .101$ ln OLS, $p = .368$ NB; SI Table 9b, p. 17 [16]), asks directly for bipolar group preferences, assumes without measurement that managers held "no a priori discriminatory attitudes" (p. 1), and never checks randomized colour-label invariance (`blue_advantage` in `manager survey data OSF.dta`). The decisive control-arm, demand, and prior-attitude threats cannot be tested from the released Study 6 data.

---

## Part 2: Proposed Checks

Five checks pass both the flip test and the degree-of-freedom / vulnerable-assumption test. Two are core corrections targeting focal claims C1–C3 (`outcome_blind`), and three are separate diagnostic / changed-estimand checks targeting C3's causal identification, C1–C2's preregistered real-effort productive-output construct, and SC4's consequential absence claim. All checks refit faithful translated anchors in the pinned R 4.6.1 runtime (`anchor_mode: "translated"`), keeping every sample filter and variable coding from `dossier/code_static/replication code.do` intact.

---

### Check 1: Random-Effects Meta-Analysis (REML with Modified Knapp–Hartung Adjustment) Across Studies 1–5

**Claims and statistic IDs.**
Focal claims **C1** (`p4_meta_dis_ctrl_d`, `p4_meta_dis_ctrl_ci_lo`, `p4_meta_dis_ctrl_ci_hi`, `p4_meta_dis_ctrl_p`, `p4_meta_adv_ctrl_d`, `p4_meta_adv_ctrl_ci_lo`, `p4_meta_adv_ctrl_ci_hi`, `p4_meta_adv_ctrl_p`, `fig2_meta_adv_p`, `fig2_meta_dis_p`) and **C2** (`p4_meta_dis_adv_d`, `p4_meta_dis_adv_ci_lo`, `p4_meta_dis_adv_ci_hi`, `p4_meta_dis_adv_p`).

**Threat and evidence.**
The headline pooled tests for C1 and C2 rely on a fixed-effect mini meta-analysis adapted from Goh, Hall & Rosenthal (2016) (paper pp. 4, 8; SI Table 8, p. 15 [14]; publisher workbook `41562_2023_1703_MOESM4_ESM.xlsx`, sheet `tokens and ln_numbersearches`). Fixed-effect pooling assumes a single common true effect size ($\tau^2 = 0$) across all five experiments and constructs confidence intervals from standard normal quantiles ($\pm 1.96$). Yet Studies 1–5 deliberately combine distinct constructs (stated token transfers in Studies 1–2 vs. real number searches in Studies 3–5), participant pools (students vs. mTurk), incentive structures (raffle tickets vs. guaranteed cash bonus), and workplace group sizes (2 vs. 4 workers; Table 1, p. 3). Table S8 (SI p. 15 [14]) shows substantial between-study dispersion—for example, Disadvantage vs. Control spans $d = -0.94$ (Study 1) to $-0.34$ (Study 5), and Disadvantage vs. Advantage spans $-0.56$ (Study 2) to $-0.20$ (Study 3). Treating these five heterogeneous paradigms as repeated draws from one common parameter understates uncertainty and produces anticonservative inference for broad generalizations about "work effort."

**Single change and full effective specification.**
*Anchor:* Filter `combined data OSF.dta` to `sample == 1` and nonmissing `cond` ($N = 1,041$: Study 1 $n = 101$, Study 2 $n = 96$, Study 3 $n = 68$, Study 4 $n = 258$, Study 5 $n = 518$). Within each study $s \in \{1,\dots,5\}$, compute the three pairwise standardized mean differences $d_s$ on `tokens` (Studies 1–2) and `ln_numbersearches` (Studies 3–5) using the exact within-study pooled-SD definition and sampling variance $v_s$ translated line-by-line from the Goh et al. workbook sheet `tokens and ln_numbersearches`, then pool via fixed-effect inverse-variance weighting (`metafor::rma(yi = d_s, vi = v_s, method = "FE", test = "z")`).
*Single change:* Replace the fixed-effect normal-approximation pooling (`method = "FE", test = "z"`) with a **random-effects meta-analysis estimated by REML with the modified Knapp–Hartung (mKH) $t$-adjustment** ($df = k - 1 = 4$, per Röver, Knapp, & Friede 2015) on the exact same five study-level inputs $(d_s, v_s)$. Specifically, for each contrast fit both `metafor::rma(yi = d_s, vi = v_s, method = "REML", test = "knha")` and `metafor::rma(yi = d_s, vi = v_s, method = "REML", test = "t")`, enforce the standard mKH truncation $\text{SE}_{\text{mKH}} = \max(\text{SE}_{\text{knha}}, \text{SE}_{\text{REML}})$ so that $Q < k - 1$ never spuriously narrows the interval below the unadjusted REML SE, and compute two-tailed $p$-values and 95% CIs using the $t_4$ distribution ($\hat{d}_{\text{REML}} \pm t_{4, 0.975} \cdot \text{SE}_{\text{mKH}}$). No covariates or nuisance terms enter the primary model; report $\hat{\tau}^2$, $I^2$, Cochran's $Q$, and $p_Q$.
*Companion diagnostic cell (separate, non-core):* Fit a mixed-effects meta-regression (`metafor::rma(yi = d_s, vi = v_s, mods = ~ method_tokens, method = "REML", test = "knha")` with the mKH safeguard, $df = 3$) testing whether stated-effort studies (`method_tokens = 1`, Studies 1–2) produce systematically larger effects than real-effort studies (`method_tokens = 0`, Studies 3–5), and report the real-effort-only Studies 3–5 REML+mKH estimate ($k = 3, df = 2$) alongside it.

**Cells compared.**
Core C1 (combination = `all`, both cells required): (1) Disadvantage vs. Control (`dis_vs_ctrl`) and (2) Advantage vs. Control (`adv_vs_ctrl`). Core C2 (single cell): (3) Disadvantage vs. Advantage (`dis_vs_adv`). Companion non-core diagnostic cells: `method_tokens` moderator contrast and Studies 3–5 real-effort-only contrasts.

**Standing, estimand relation, role, and blinding.**
*Standing:* `correction`. By methodological consensus (Hedges & Vevea 1998; Borenstein et al. 2010; IntHout, Ioannidis, & Borm 2014; Röver, Knapp, & Friede 2015), fixed-effect meta-analysis assuming $\tau^2 = 0$ is invalid when synthesizing substantively heterogeneous experimental designs to support population-general claims, and normal quantiles are anticonservative at $k = 5$.
*Estimand relation:* `same_estimand` for the three 5-study pooled REML+mKH contrasts (same five-study scope, contrasts, and within-study standardized $d$ scale). The companion paradigm-moderation and Studies 3–5 cells are `diagnostic` / `changed_estimand`.
*Role:* `core` for the three 5-study REML+mKH contrasts; `separate` for the companion paradigm-stratification cells.
*Blinding:* `outcome_blind`.

**Verdict rule and margin.**
Apply the directional calibration rule in `rubrics/verdict_calibration.md`, orienting each contrast so that the claimed effort reduction is positive ($b = -\hat{d}_{\text{REML}}$). Because no fixed external SESOI for standardized work-effort $d$ is established in the paper (the Discussion p. 5 cites Cohen's $d = 0.20$ and treats $d \approx 0.23$ as meaningful), lock the descriptive benchmark margin $\delta = 0.5 \times |\hat{d}_0|$ (half the rerun anchor fixed-effect point estimate for each contrast: approximately $0.245$ for Disadvantage vs. Control, $0.115$ for Advantage vs. Control, and $0.135$ for Disadvantage vs. Advantage), interpreted strictly as "below half the anchor estimate in this sample." Compare the mKH 95% CI width against $1.5 \times w_0$ (where $w_0$ is the rerun anchor CI width). Note that $t_{4, 0.975} / z_{0.975} = 2.776 / 1.960 = 1.416 < 1.50$, so when $\hat{\tau}^2 \approx 0$ the mKH interval stays within $1.5 \times w_0$ (yielding `weakened_uncertain` rather than `indeterminate` if it crosses zero while reaching $\delta$).

**Gates and fallbacks.**
Gate: REML convergence achieved (`conv == TRUE`, `maxiter = 1000`, `stepadj = 0.5`), finite positive-definite variance estimate, and $\hat{\tau}^2 \ge 0$. Fallback if REML fails to converge on any contrast: Paule–Mandel heterogeneity estimator (`method = "PM"`) with the same mKH $t_4$ adjustment.

**Packages.**
`haven`, `dplyr`, `metafor`.

**What a sceptic would conclude from each outcome.**
If all three contrasts `hold`, a sceptic would accept that C1 and C2 survive accounting for between-study heterogeneity and small-$k$ uncertainty across the five experiments (while still noting any paradigm gap shown in the companion `method_tokens` diagnostic). If Advantage vs. Control or Disadvantage vs. Advantage becomes `weakened_uncertain` or `indeterminate` (interval crosses zero once between-study heterogeneity and $t_4$ degrees of freedom are recognized), a sceptic would conclude that pooling five heterogeneous paradigms does not provide decisive evidence for the smaller contrasts—particularly if the companion diagnostic shows that effects are concentrated in stated-effort token games. If a contrast `does_not_hold`, the corresponding claim is not supported under a valid cross-study synthesis.

**Expected duration.**
Under 1 minute.

---

### Check 2: Causal Mediation Relaxing Exposure–Mediator Homogeneity (`cond × z_slope`) for C3

**Claims and statistic IDs.**
Focal claim **C3** (`stab15_log_adv_diff_b`, `stab15_log_adv_diff_se`, `stab15_log_adv_diff_p`, `stab15_log_dis_diff_b`, `stab15_log_dis_diff_se`, `stab15_log_dis_diff_p`, `p4_med_adv_pct`, `p4_med_dis_pct`, `fig3_adv_reduced_p`, `fig3_adv_full_p`, `fig3_dis_reduced_p`, `fig3_dis_full_p`).

**Threat and evidence.**
The paper's headline mediation analysis (`dossier/code_static/replication code.do`, line 271: `khb reg z_ln_effort i.cond || z_slope if sample==1, disentangle`; paper p. 4, Fig. 3; SI Table 15, p. 25 [24]) imposes a linear, non-interacted outcome model that forces the mediator-to-outcome slope (`z_slope -> z_ln_effort`) to be identical across Control, Advantage, and Disadvantage and across all four pooled studies (Studies 2–5). Yet Fig. 1 (p. 4) and `dossier/schema_summary.md` (lines 51–70) reveal asymmetric boundary compression across arms: in Advantage, a low slope reflects a high expected bonus even at low effort (ceiling near 100% / 5), whereas in Disadvantage, a low slope reflects a low expected bonus even at high effort (floor near 0% / 1), and in Control a flat slope reflects atypical or inattentive expectations. Furthermore, the paper itself reports that the slope–effort correlation is more than twice as large in Study 2's stated-effort token task ($\beta = 0.40$, p. 4) as in Studies 3–5's real-effort task ($\beta = 0.18$, p. 4), and mislabels Fig. 3's pooled sample as $N = 844$ when `sample == 1` with nonmissing `z_slope` spans Studies 2–5 ($N \approx 939\text{–}940$). Under causal mediation theory (Imai, Keele, & Tingley 2010; VanderWeele 2015), omitting exposure–mediator interaction ($T \times M$) when the mediator's effect varies across treatment arms yields biased natural indirect effects and proportions mediated.

**Single change and full effective specification.**
*Anchor:* Filter `combined data OSF.dta` to `sample == 1` with nonmissing `cond`, `z_ln_effort`, and `z_slope` (Studies 2–5, exact complete-case sample of `replication code.do` line 271). Refit the linear KHB decomposition in R (identical algebraically to OLS product-of-coefficients for linear models: mediator model `lm(z_slope ~ cond)` with `Control` as reference; reduced outcome model `lm(z_ln_effort ~ cond)`; full outcome model `lm(z_ln_effort ~ cond + z_slope)`; indirect effect $\hat{\alpha}_t \hat{\beta}_M$ with Sobel/delta SE matching `khb`).
*Single change:* Relax the zero-interaction constraint by adding the **exposure–mediator interaction (`cond * z_slope`)** to the outcome equation:
$$M_i = \alpha_0 + \alpha_{\text{adv}}\mathbb{I}(\text{Adv}_i) + \alpha_{\text{dis}}\mathbb{I}(\text{Dis}_i) + \varepsilon_{M,i}$$
$$Y_i = \beta_0 + \beta_{\text{adv}}\mathbb{I}(\text{Adv}_i) + \beta_{\text{dis}}\mathbb{I}(\text{Dis}_i) + \beta_M M_i + \gamma_{\text{adv}}\mathbb{I}(\text{Adv}_i)M_i + \gamma_{\text{dis}}\mathbb{I}(\text{Dis}_i)M_i + \varepsilon_{Y,i}$$
where $Y_i = \text{z\_ln\_effort}_i$ and $M_i = \text{z\_slope}_i$, with `Control` as reference and no other changes to the sample or variables. For each contrast $t \in \{\text{Adv}, \text{Dis}\}$ versus Control ($0$), compute the potential-outcomes natural indirect effects (Imai, Keele, & Tingley 2010; VanderWeele 2015):
- Treated natural indirect effect: $\text{ACME}(t) = \hat{\alpha}_t (\hat{\beta}_M + \hat{\gamma}_t)$
- Control (pure) natural indirect effect: $\text{ACME}(0; t) = \hat{\alpha}_t \hat{\beta}_M$
- Average causal mediation effect: $\overline{\text{ACME}}_t = \frac{1}{2}[\text{ACME}(t) + \text{ACME}(0; t)] = \hat{\alpha}_t (\hat{\beta}_M + \frac{1}{2}\hat{\gamma}_t)$
- Proportion mediated: $\overline{\text{ACME}}_t / \widehat{\text{TE}}_t$ (alongside $\text{ACME}(t)/\widehat{\text{TE}}_t$ and $\text{ACME}(0;t)/\widehat{\text{TE}}_t$), where $\widehat{\text{TE}}_t$ is the exact OLS mean difference.
Compute 95% confidence intervals and two-tailed $p$-values via nonparametric bootstrap (`boot::boot`, $B = 5,000$ replicates, fixed seed `20260401`, stratified by `study × cond`, BCa intervals), alongside a Wald test of $\gamma_{\text{adv}} = 0$ and $\gamma_{\text{dis}} = 0$ using HC3 robust SEs (`sandwich::vcovHC(..., type = "HC3")`).
*Companion diagnostic cell (separate, non-core):* Fit the same interacted mediation model separately within each study ($s \in \{2, 3, 4, 5\}$) and inverse-variance pool (a) across Studies 2–5 and (b) across real-effort Studies 3–5 only, isolating any distortion from pooling Study 2's stronger stated-effort correlation ($\beta = 0.40$) with real-effort Studies 3–5 ($\beta = 0.18$).

**Cells compared.**
Core C3 (combination = `all`, both cells required): (1) Advantage vs. Control $\overline{\text{ACME}}_{\text{adv}}$ and (2) Disadvantage vs. Control $\overline{\text{ACME}}_{\text{dis}}$ (exact symmetric potential-outcomes generalizations of the KHB indirect effects `stab15_log_adv_diff_b` and `stab15_log_dis_diff_b`). Companion diagnostic cells: arm-specific $\text{ACME}(t)$ vs. $\text{ACME}(0; t)$, interaction coefficients $\hat{\gamma}_t$, and study-stratified (Studies 2–5 and Studies 3–5 real-effort-only) indirect effects.

**Standing, estimand relation, role, and blinding.**
*Standing:* `correction`. Causal mediation consensus (Imai, Keele, & Tingley 2010; VanderWeele 2015) establishes that constraining exposure–mediator interaction to zero yields inconsistent indirect effects whenever the mediator's relationship with the outcome varies across treatment arms, whereas the interacted specification remains consistent under both zero and nonzero interaction. Given the opposite floor/ceiling semantics of `performance_slope` in Advantage versus Disadvantage, assuming $\gamma_t = 0$ is clearly inferior.
*Estimand relation:* `same_estimand` for the pooled Studies 2–5 $\overline{\text{ACME}}_t$ contrasts (same population, treatment contrasts, mediator, and standardized log-effort scale; reduces identically to the anchor KHB indirect effect when $\gamma_t = 0$). The Studies 3–5 real-effort-only cell is `changed_estimand`.
*Role:* `core` for the pooled Studies 2–5 $\overline{\text{ACME}}_t$ contrasts; `separate` for the study-stratified and arm-specific decomposition diagnostics.
*Blinding:* `outcome_blind`.

**Verdict rule and margin.**
Apply the directional calibration rule in `rubrics/verdict_calibration.md`, orienting the claimed negative indirect effects to be positive ($b = -\overline{\text{ACME}}_t$). Lock the descriptive benchmark margin $\delta = 0.5 \times |\hat{b}_0|$ (half the rerun KHB anchor indirect effect for each contrast: approximately $0.075$ SD for Advantage vs. Control and $0.095$ SD for Disadvantage vs. Control), compared against the anchor CI width $w_0$ ($1.5 \times w_0$ threshold). Both Advantage and Disadvantage cells must hold for C3 to hold (`combination: all`).

**Gates and fallbacks.**
Gate: Zero failed or NA bootstrap replicates out of $B = 5,000$ and finite BCa bias/acceleration constants. Fallback if BCa acceleration is undefined or numerically unstable on any estimand: use percentile bootstrap 95% CIs (`boot.ci(..., type = "perc")`) from the exact same $B = 5,000$ draws, cross-checked against HC3 multivariate delta-method SEs.

**Packages.**
`haven`, `dplyr`, `boot`, `sandwich`, `lmtest`, `metafor` (for companion study-stratified pooling).

**What a sceptic would conclude from each outcome.**
If both $\overline{\text{ACME}}_t$ cells `hold` and $\text{ACME}(t)$ agrees closely with $\text{ACME}(0; t)$ (with small $\hat{\gamma}_t$), a sceptic would conclude that C3 is not an artifact of assuming homogeneous mediator slopes across arms (though observational confounding in Check 3 remains). If $\hat{\gamma}_t$ is substantial—for example, if `z_slope` predicts effort in Control or Disadvantage but weakly or negatively within Advantage, pulling $\overline{\text{ACME}}_{\text{adv}}$ below $\delta$ (`weakened_smaller`), crossing zero (`weakened_uncertain` / `indeterminate`), or failing (`does_not_hold`)—a sceptic would conclude that the pooled KHB mediation estimate overstated decoupling's role by projecting one arm's observational slope onto another arm where the mechanism does not operate.

**Expected duration.**
Under 1 minute.

---

### Check 3: Identification Audit of C3 Mediation — Competing Reward-Level Pathway (`z_bonus_level`) and Sequential-Ignorability Sensitivity ($\rho^*$)

**Claims and statistic IDs.**
Focal claim **C3** (`stab15_log_adv_diff_b`, `stab15_log_adv_diff_se`, `stab15_log_dis_diff_b`, `stab15_log_dis_diff_se`, `p4_med_adv_pct`, `p4_med_dis_pct`).

**Threat and evidence.**
C3 makes a causal mediation claim from a measured, unrandomized mediator (`intake/claims.md`, line 57), which requires sequential ignorability (Imai, Keele, & Tingley 2010): no post-treatment confounding by co-manipulated variables and no unmeasured pre-treatment confounding of the mediator–outcome path. Two direct threats appear in the paper and schema. First, the discrimination manipulation simultaneously shifts **overall expected reward likelihood** in opposite directions (+15.2 pp for Advantage, −14.2 pp for Disadvantage; paper p. 3; `s2_tokens_mean` in Study 2, `bonus_chance` in Studies 3–5). Because the underlying rating items are heavily bounded (`s2_tokens_0`: 81.6% floor; `s2_tokens_10`: 66.0% ceiling; `muchlower_score`: 42.9% floor; `muchhigher_score`: 48.1% ceiling; `dossier/schema_summary.md`, lines 51–66), shifts in overall reward level mechanically compress the telescoping endpoint slope `(Y_max - Y_min) / K` in opposite directions in Advantage vs. Disadvantage while plausibly affecting effort directly (complacency when guaranteed a bonus; discouragement when hopeless). Omitting overall reward level from `replication code.do` line 271 confounds the claimed *coupling* (slope) pathway with the *reward-level* pathway. Second, any unmeasured participant characteristic (e.g., conscientiousness, intrinsic motivation, survey attentiveness) that increases both reported slope steepness and search persistence induces positive residual correlation $\rho = \text{Corr}(\varepsilon_M, \varepsilon_Y)$, generating a spurious indirect effect. Additionally, `performance_slope` discards interior ratings and contains an out-of-bounds value (`32.5 > 25`; `dossier/schema_summary.md`, line 172).

**Single change and full effective specification.**
*Anchor:* Same translated Studies 2–5 linear KHB anchor as Check 2 (`sample == 1`, nonmissing `cond`, `z_ln_effort`, `z_slope`).
*Diagnostic Leg 3A (Path-specific decomposition with competing reward-level mediator):* Construct within-study standardized overall reward expectation level `z_bonus_level` (standardizing `s2_tokens_mean` within Study 2 and `bonus_chance` within each of Studies 3–5 over `sample == 1`), and add `z_bonus_level` as a simultaneous second mediator in the linear mediation system (VanderWeele & Vansteelandt 2014):
- Mediator 1 (`z_slope`): `lm(z_slope ~ cond)`
- Mediator 2 (`z_bonus_level`): `lm(z_bonus_level ~ cond)`
- Joint outcome model: `lm(z_ln_effort ~ cond + z_slope + z_bonus_level)`
Estimate the **coupling-specific indirect effect** ($\hat{\alpha}_{\text{slope}, t} \hat{\beta}_{\text{slope} \mid \text{level}}$) and the **reward-level-specific indirect effect** ($\hat{\alpha}_{\text{level}, t} \hat{\beta}_{\text{level} \mid \text{slope}}$) for $t \in \{\text{Adv}, \text{Dis}\}$, with nonparametric BCa bootstrap 95% CIs (`boot::boot`, $B = 5,000$, seed `20260402`, stratified by `study × cond`). As a clean measurement check within Leg 3A, also refit the single-mediator anchor replacing `z_slope` with the within-study standardized **non-telescoping all-levels OLS slope** (each respondent's OLS slope across all 6 token levels `{0, 2, 4, 6, 8, 10}` in Study 2 or all 5 ordinal performance levels `{1, 2, 3, 4, 5}` in Studies 3–5, which uses all interior ratings and automatically repairs the impossible `32.5` value).
*Diagnostic Leg 3B (Sequential-ignorability sensitivity and observed confounding):* Using the exact closed-form Gaussian sensitivity equations of Imai, Keele, & Tingley (2010, Theorem 2) evaluated across $\rho \in [-0.90, 0.90]$ in steps of $0.005$ on the anchor Studies 2–5 fit, compute for both Advantage and Disadvantage: (i) $\rho^* = \hat{\beta}_M (\hat{\sigma}_M / \hat{\sigma}_Y)$, the residual error correlation at which $\text{ACME}(\rho) = 0$; (ii) $\rho^*_{\text{CI}}$, the smallest $|\rho|$ at which the 95% CI of $\text{ACME}(\rho)$ includes zero; and (iii) the corresponding shared residual variance product $(\rho^*)^2 = \tilde{R}^2_M \tilde{R}^2_Y$. Repeat both the mediation estimate and $\rho^*$ on Studies 4–5 after adjusting both mediator and outcome models for all nine released pre-treatment demographics (`age`, `woman_other`, `nonwhite`, `college`, `working`, `manage`, `house_income`, `sses`, `pol`).

**Cells compared.**
Leg 3A: Advantage vs. Control and Disadvantage vs. Control coupling-specific indirect effects (net of `z_bonus_level`) and non-telescoping all-levels OLS slope indirect effects, compared against the anchor single-mediator KHB indirect effects. Leg 3B: $\rho^*$, $\rho^*_{\text{CI}}$, and $(\rho^*)^2$ in Studies 2–5 (unadjusted) and Studies 4–5 (demographic-adjusted).

**Standing, estimand relation, role, and blinding.**
*Standing:* `diagnostic` / `stress_test` for Leg 3B (sensitivity bound on an untestable identifying assumption); `equally_defensible` / `diagnostic` for Leg 3A (isolates the theoretically claimed coupling pathway from the co-manipulated reward-level pathway and tests endpoint telescoping).
*Estimand relation:* `changed_estimand` / `diagnostic` (Leg 3A shifts from the marginal indirect effect to the path-specific indirect effect net of overall reward level; Leg 3B diagnoses sequential ignorability).
*Role:* `separate` (never alters C3's core claim label; qualifies causal interpretation).
*Blinding:* `outcome_blind`.

**Verdict rule and margin.**
For Leg 3A, report estimates, 95% bootstrap CIs, and calibrated directional comparisons against the anchor descriptive margin $\delta = 0.5 \times |\hat{b}_0|$ (approximately $0.075$ SD for Advantage and $0.095$ SD for Disadvantage), alongside the separate proportions mediated by slope versus reward level. For Leg 3B, report exact $\rho^*$, $\rho^*_{\text{CI}}$, and $(\rho^*)^2$ as a continuous identification-robustness metric (no artificial pass/fail cutoff; contextualized via Imai et al. 2010: $|\rho^*| < 0.20$, i.e., $(\rho^*)^2 < 0.04$, implies that even a modest unmeasured trait confounder suffices to nullify the indirect effect).

**Gates and fallbacks.**
Gate: Verify finite BCa bootstrap intervals ($B = 5,000$, zero NA draws) and check variance inflation factor (VIF) between `z_slope` and `z_bonus_level` overall and within each arm. Fallback: Percentile bootstrap 95% CIs (`type = "perc"`) if BCa acceleration fails; if within-arm VIF exceeds 10, report collinearity diagnostics alongside the joint decomposition. For Studies 4–5 covariate adjustment, use complete cases on the demographic block and report exact retained $N$.

**Packages.**
`haven`, `dplyr`, `boot`, `sandwich`, `lmtest`.

**What a sceptic would conclude from each outcome.**
If the coupling-specific indirect effect in Leg 3A remains substantial (and similar under the non-telescoping all-levels OLS slope) while `z_bonus_level` accounts for little of the indirect effect, a sceptic would grant that the observed association tracks perceived marginal returns rather than merely overall reward probability or endpoint truncation. If adding `z_bonus_level` sharply attenuates or reverses the coupling-specific indirect effect (especially in Advantage or Disadvantage), a sceptic would conclude that C3 conflated effort–reward decoupling with overall expectations of winning or losing. Independently, if Leg 3B yields $|\rho^*| \approx 0.14$ (with $|\rho^*_{\text{CI}}| < 0.10$) and pre-treatment demographics shift the estimate, a sceptic would conclude that C3's observational mediation claim is highly fragile to plausible unmeasured confounding by participant conscientiousness or task engagement.

**Expected duration.**
Under 1 minute.

---

### Check 4: Real-Effort Construct Alignment — Preregistered Productive Work Output (`score` = Number of Correct Searches) in Studies 3–5

**Claims and statistic IDs.**
Focal claims **C1** (`p4_meta_dis_ctrl_d`, `p4_meta_adv_ctrl_d`) and **C2** (`p4_meta_dis_adv_d`), evaluated on the real-effort paradigm (Studies 3–5) using the preregistered productive-output DV `score` (anchored against the Studies 3–5 pooled `ln_numbersearches` and `nbreg numbersearches` contrasts in SI Tables 8 and 9a–9b, SI pp. 15–17 [14–16]).

**Threat and evidence.**
The paper frames its conclusions around real workplace productivity ("work productivity for 'all' workers," "drain on work organizations and economies," p. 6), and in Studies 3–5 *"each correct number search contribut[ed] to the organization"* (pp. 3, 7). Accordingly, `# Correct` (`score`) was explicitly **preregistered as a dependent variable in both Study 4 and Study 5** (SI Table 18, p. 29 [28]), deposited in `combined data OSF.dta` (`0` to `29`, zero missing in Studies 3–5; `dossier/schema_summary.md`, line 71), and included as a sheet (`number correct, ln`) in the publisher workbook (`dossier/schema_summary.md`, line 198). Yet `score` is omitted from every reported table in the paper and supplement on the grounds that it correlated $r = 0.91$ with attempts and `% Correct` did not consistently differ across conditions (p. 7; SI p. 22 [21]). However, $r = 0.91$ leaves ~17% unshared variance, and SI Table 12 (p. 22 [21]) shows that Disadvantaged workers actually achieved slightly *higher* accuracy in Study 4 (+4.2 pp vs. Control) and Study 5 (+3.2 pp vs. Control; +4.3 pp vs. Advantaged, $p = .074$). Because productive output equals `attempts × accuracy`, higher accuracy among Disadvantaged workers directly counteracts their fewer attempts—potentially narrowing or erasing C2 (Disadvantage vs. Advantage) and C1 (Advantage vs. Control) on actual productive output. Moreover, because `score` contains exact zeros (2.2%; `dossier/schema_summary.md`, line 71), $\ln(\text{score})$ is undefined and a count/arithmetic-mean estimator is required.

**Single change and full effective specification.**
*Anchor:* Filter `combined data OSF.dta` to `sample == 1 & study >= 3` ($N = 844$: Study 3 $n = 68$, Study 4 $n = 258$, Study 5 $n = 518$). Refit the Studies 3–5 pooled negative binomial model on `numbersearches` (SI Tables 9a–9b, `replication code.do` line 241) and the Studies 3–5 pooled standardized OLS model on `z_ln_effort` (SI Table 8, line 170) as the real-effort anchors.
*Single change:* Replace attempted searches (`numbersearches` / `ln_numbersearches`) with the preregistered productive-output count **`score`** (number of searches answered correctly), modeled on the arithmetic-mean count scale with study fixed effects (avoiding a degenerate random intercept on $k = 3$ studies):
1. *Primary specification (count scale):* Fit `MASS::glm.nb(score ~ cond + factor(study))` (log link, `Control` as reference, negative binomial dispersion $\theta$ estimated by maximum likelihood, consistent with the authors' own conclusion in SI Section 7.1.5 that negative binomial is the preferred count model for overdispersed searches). Extract all three pairwise log rate-ratio contrasts (`dis_vs_ctrl`, `adv_vs_ctrl`, `dis_vs_adv`) and two-tailed 95% CIs via `emmeans::emmeans(..., ~ cond)` and `pairs()`, with HC3 robust variance cross-check (`sandwich::vcovHC(..., type = "HC3")` via `lmtest::coeftest`).
2. *Companion standardized-scale cell:* Standardize `score` within each study ($s \in \{3, 4, 5\}$, `sample == 1`) to `z_score`, fit per-study OLS `lm(z_score ~ cond)` to obtain study-level $d_s$ and $v_s$, and pool via both study-fixed-effects OLS (`lm(z_score ~ cond + factor(study))` with HC3 SEs) and REML + mKH meta-analysis (`metafor::rma`, $k = 3, df = 2$) for direct comparison with Studies 3–5 `z_ln_effort` and `z_effort` in SI Table 8.

**Cells compared.**
Three pairwise contrasts on `score` in Studies 3–5: (1) Disadvantage vs. Control, (2) Advantage vs. Control, and (3) Disadvantage vs. Advantage, compared against the rerun Studies 3–5 real-effort `numbersearches` anchors.

**Standing, estimand relation, role, and blinding.**
*Standing:* `equally_defensible` / `diagnostic` construct-alignment test (per `rubrics/selection_and_standing.md`, Section 4, deposited unreported outcomes are eligible strictly as separate checks).
*Estimand relation:* `changed_estimand` (shifts both outcome construct—from attempts to preregistered correct answers—and scope—from Studies 1–5 stated+real to Studies 3–5 real effort only).
*Role:* `separate` (never changes C1 or C2's core verdict labels; tests whether the real-effort claims extend to preregistered organizational output).
*Blinding:* `outcome_blind`.

**Verdict rule and margin.**
Apply the directional rule in `rubrics/verdict_calibration.md`, oriented positive in the claimed reduction direction, with descriptive margin $\delta = 0.5 \times |\hat{b}_0|$ anchored to the rerun Studies 3–5 pooled negative-binomial `numbersearches` contrast (approximately $0.11$ log-rate units for Disadvantage vs. Control, $0.05$ for Advantage vs. Control, and $0.06$ for Disadvantage vs. Advantage) for the primary count model, and $0.5 \times |\hat{d}_0|$ anchored to the rerun Studies 3–5 `z_ln_effort` contrast (approximately $0.205$, $0.09$, and $0.11$ SD) for the companion standardized leg.

**Gates and fallbacks.**
Gate: `MASS::glm.nb` converges (`converged == TRUE`), finite positive dispersion $\hat{\theta} > 0$, and likelihood-ratio overdispersion test against Poisson significant at $p < .05$. Fallback if `MASS::glm.nb` fails to converge: fit `glmmTMB::glmmTMB(score ~ cond + factor(study), family = nbinom2())`; if overdispersion is absent ($\hat{\theta} \to \infty$ or LRT $p \ge .05$), fall back to quasi-Poisson GLM (`glm(..., family = quasipoisson())`) with HC3 SEs.

**Packages.**
`haven`, `dplyr`, `MASS`, `glmmTMB`, `emmeans`, `sandwich`, `lmtest`, `metafor`.

**What a sceptic would conclude from each outcome.**
If all three contrasts on `score` hold at comparable magnitudes to `numbersearches`, a sceptic would accept that discrimination reduces actual productive output delivered to the organization, not merely raw attempt volume. If Advantage vs. Control or Disadvantage vs. Advantage weakens (`weakened_smaller`, `weakened_uncertain`, or `does_not_hold`) on `score` because higher accuracy offsets fewer attempts, a sceptic would conclude that the paper's headline claims of reduced organizational productivity—and the performance gap motivating Study 6's self-fulfilling prophecy—are substantially weaker on the preregistered output measure than on log-transformed attempts.

**Expected duration.**
Under 1 minute.

---

### Check 5: Equivalence Test (TOST) of Study 5's Majority/Minority Moderation Absence Claim (SC4) and Unreported Experimental Re-Coupling Diagnostic

**Claims and statistic IDs.**
Secondary absence claim **SC4** (`intake/claims.md`, line 86: *"numerical majority/minority status affected expectations of reward but did not affect work effort"*, paper p. 3; *"we did not find that category size moderated the effects of advantage or disadvantage on work effort... robust to category size and minority or majority status. We therefore pooled data across minority/majority conditions"*, SI Section 7.2, pp. 37–40 [36–39]; SI Table 23). Also directly informs the design and mediation logic of C1–C3.

**Threat and evidence.**
Study 5 ($N = 518$, half of the entire paper's analytic sample) was preregistered as a 2 × 3 factorial experiment crossing condition with numerical majority/minority status (`s5_majority`) specifically to test whether in-group competition among advantaged majority workers re-couples effort and reward and restores work effort (SI p. 37 [36]). Supplementary Table 22 (SI p. 38 [37]) confirms that `s5_majority` cut perceived reward-expectation shifts roughly in half (`Advantaged × Majority` on `bonus_chance`: $b = -13.20, p < .001$; `Disadvantaged × Majority`: $b = +9.76, p < .001$). Yet the authors inferred *absence of moderation on work effort* and collapsed Study 5 into a 3-arm design solely from non-significant interaction $p$-values in SI Table 23 (`Advantaged × Majority` on `ln_numbersearches`: $b = +0.004, SE = 0.18, p = .983$; `Disadvantaged × Majority`: $b = +0.16, SE = 0.17, p = .364$). Because the interaction SEs are approximately $0.21\text{–}0.22$ SD on the standardized scale, the study had virtually no power to rule out even massive moderation (including complete attenuation of the Advantage effect or a >50% attenuation of the Disadvantage effect). Furthermore, `dossier/code_static/replication code.do` (lines 441–479) never tested whether `cond × s5_majority` significantly shifted the actual mediator `performance_slope`—an unreported manipulation check of the paper's own causal mechanism (C3).

**Single change and full effective specification.**
*Anchor:* Filter `combined data OSF.dta` to `sample == 1 & study == 5` ($N = 518$). Refit the SI Table 23 Model 2 OLS specification (`replication code.do`, line 463: `lm(ln_numbersearches ~ cond * s5_majority)`) and its within-study standardized equivalent `lm(z_ln_effort ~ cond * s5_majority)` (where `z_ln_effort` has SD = 1 within Study 5, `Control` and `Minority` (`s5_majority == 0`) as references), reproducing the two-tailed null-hypothesis tests for `Advantaged × Majority`, `Disadvantaged × Majority`, and the main effect of `Majority`.
*Single change:* Replace the invalid absence-from-non-significance inference with a **Two One-Sided Tests (TOST) equivalence procedure** (Lakens 2017) using HC3 heteroskedasticity-consistent standard errors (`sandwich::vcovHC(..., type = "HC3")`) and 90% confidence intervals ($\alpha = .05$ per one-sided test) on the standardized `z_ln_effort` interaction terms (`Advantaged × Majority`, `Disadvantaged × Majority`) and the overall `Majority` main effect (from the additive model `lm(z_ln_effort ~ cond + s5_majority)`), evaluated against a fixed, justified SESOI (detailed below).
*Companion diagnostic cell (unreported Study 5 mediator test):* Fit `lm(z_performance_slope ~ cond * s5_majority)` and `lm(performance_slope ~ cond * s5_majority)` on the exact same Study 5 sample (`sample == 1 & study == 5`, HC3 SEs) to verify whether `s5_majority` experimentally re-coupled `performance_slope` (as implied by SI Table 22's endpoint shifts) and compare the implied mediated effort shift under C3 ($\hat{\alpha}_{\text{int}} \hat{\beta}_M$) against the observed Study 5 effort interaction.

**Cells compared.**
Primary SC4 equivalence cells (all evaluated on `z_ln_effort` in Study 5): (1) `Advantaged × Majority` interaction, (2) `Disadvantaged × Majority` interaction, and (3) `Majority` main effect (additive model). Companion diagnostic cells: `Advantaged × Majority` and `Disadvantaged × Majority` effects on `z_performance_slope` (and unstandardized `performance_slope`).

**Standing, estimand relation, role, and blinding.**
*Standing:* `correction` for SC4's absence inference (inferring absence of moderation solely from $p > .05$ without an equivalence test is invalid by methodological consensus; Lakens 2017).
*Estimand relation:* `same_estimand` for SC4 (same Study 5 population, factorial interaction contrasts, and standardized log-effort scale); `diagnostic` for the companion `performance_slope` manipulation-check cell.
*Role:* `separate` (targets documented secondary claim SC4 from `intake/claims.md`; never alters any focal claim label).
*Blinding:* `prior_informed` (`origin: prior_knowledge`). Although `intake/prior_knowledge.md` does not mention a TOST equivalence test or the unreported `performance_slope` interaction, line 6 notes that Torka et al.'s (2026) preregistration review evaluates the implications of collapsing Study 5's design; declaring `prior_informed` ensures full transparency with zero risk to outcome-blind focal claim verdicts because a secondary-claim check is strictly `separate`.

**Verdict rule and margin.**
Apply the **Equivalence claim (fixed margin)** rule from `rubrics/verdict_calibration.md` at the 90% CI level ($\alpha = .05$ TOST):
- *Primary fixed SESOI:* $|\Delta| = 0.20$ SD on within-study standardized `z_ln_effort`. This margin is anchored in two non-arbitrary, literature- and paper-backed benchmarks: (a) Cohen (1988) and Funder & Ozer (2019)—both cited by the authors on p. 5 (Refs. 42 and 45) to argue that small effects of this order are substantively important in organizational behavior—establish $d = 0.20$ as the standard small effect size; and (b) an interaction of $0.20$ SD equals 87% of the paper's own headline Advantage main effect ($d = -0.23$) and 41% of its Disadvantage main effect ($d = -0.49$), matching the paper's own theoretical prediction that numerical majority status cuts discrimination's effect roughly in half (as observed for reward expectations in SI Table 22).
- *Lenient benchmark SESOI (reported alongside for calibration):* $|\Delta| = 0.30$ SD, directly matching the smallest effect size the authors powered for in this paper (Study 6, p. 7) and their Discussion characterization of the Advantage effect ($d_s \approx 0.30$, p. 5).
Under the rubric, SC4 `holds` only if the entire 90% CI lies within $[-\Delta, +\Delta]$; `does_not_hold` if the 90% CI excludes zero and the point estimate is at or beyond $\pm\Delta$; `weakened_uncertain` if it excludes zero with a smaller estimate; and `indeterminate` otherwise.

**Gates and fallbacks.**
Gate: Positive-definite design matrix across all six `cond × s5_majority` cells ($n > 50$ per cell expected in Study 5) and finite HC3 leverage weights ($h_{ii} < 1$). Fallback if HC3 encounters numerical instability (not expected in a balanced 2 × 3 factorial design): use HC2 or classical OLS SEs and report the cause.

**Packages.**
`haven`, `dplyr`, `sandwich`, `lmtest`, `emmeans`.

**What a sceptic would conclude from each outcome.**
If the 90% CIs for both `Advantaged × Majority` and `Disadvantaged × Majority` fail to lie inside $[-0.20, +0.20]$ SD (and even $[-0.30, +0.30]$ SD), yielding `indeterminate`, a sceptic would conclude that Study 5 provides **no evidence of absence** for category-size moderation—the interaction test was simply too imprecise to rule out a 50%–100% attenuation of discrimination's effort effects, weakening the justification for collapsing Study 5's preregistered design. If the companion diagnostic simultaneously shows that `s5_majority` strongly re-coupled `performance_slope` while producing near-zero effort shift in Advantage, a sceptic would further view Study 5 as unresolved tension for C3's decoupling mechanism. Conversely, if the 90% CIs fall cleanly inside $[-0.20, +0.20]$ SD (`holds`), a sceptic would accept SC4's absence claim at the small-effect threshold.

**Expected duration.**
Under 1 minute.

---

### Threats the Released Data Cannot Test (`unresolved_threats`)

Several consequential design, construct, and data-provenance threats cannot be tested from the released OSF files and must be carried forward as explicit scope limits rather than repaired by modeling:

1. **Study 6 lack of a control group, experimental demand, and unverified "no a priori discriminatory attitudes" premise (C4).** Study 6 is a single-group vignette telling managers one sole fact—that one arbitrary group works 12% harder than the other—and immediately requesting bipolar Red-vs-Blue competence and personnel preferences (pp. 5, 8). Without a control arm (e.g., 0% difference, noisy individual records, or contextual information) or baseline attitude measures, the released data cannot separate genuine stereotype formation and self-fulfilling prophecy from experimental demand or rational inference given zero other information. Nor can the data test how managers would react if told the actual uncertainty of the Study 4 contrast ($p = .396$ raw / $.101$ ln).
2. **Unreleased Study 6 exclusions and open-ended responses (C4, SC5).** Twelve of 119 recruited Study 6 managers were excluded, and neither their records nor the open-ended text responses supporting SC5 (48% caution, 78% claiming ability to identify Red/Blue types; p. 5) were released (`dossier/schema_summary.md`, lines 203, 208). Selection bias from Study 6 exclusions and inter-coder reliability of SC5 cannot be audited.
3. **Unreleased exclusion-reason logs and missing participant IDs in Studies 1–5 (C1–C3).** `combined data OSF.dta` releases only the composite binary flag `sample`, bundling pre-treatment CAPTCHA/bot failures with post-treatment manipulation-check and suspicion exclusions (`dossier/schema_summary.md`, lines 204–206). It is therefore impossible to retain post-treatment manipulation/suspicion failures while still excluding pre-treatment bots. Likewise, the absence of participant or session keys prevents distinguishing whether any of the 79 exact duplicate rows (particularly in Studies 1–2, where demographics were not collected) reflect repeat participants versus discrete-value collisions (`dossier/schema_summary.md`, lines 38–40, 175).
4. **External validity of overt, one-shot, arbitrary-category discrimination (C1–C4).** As the authors note (p. 6), all five worker experiments operationalize discrimination as an explicit, one-shot stated preference over arbitrary "Red" and "Blue" labels with fictitious coworkers and managers (and with guaranteed $5 payout regardless of performance on mTurk; p. 7). Generalization to subtle, repeated, identity-linked workplace discrimination (race, gender, disability) and to real-world economic productivity cannot be tested from these files.
5. **Unmeasured pre-treatment and post-treatment confounding of the observational mediator (C3).** Because `performance_slope` was never independently randomized across Studies 2–5 (only shifted jointly with overall reward expectations by `cond` and Study 5's `s5_majority`), no regression adjustment on the released files can establish sequential ignorability; Check 3 quantifies sensitivity ($\rho^*$) rather than identifying the causal mediation effect.
6. **Absence of a testable core check likely to flip C4.** Aside from the untestable Study 6 design limits above, the remaining testable vulnerabilities in `manager survey data OSF.dta` (`manage == 0` for 10.3% of respondents, untested colour-label moderation `blue_advantage`, and skewness/ceiling clustering) are unlikely to overturn C4's large competence and work-advancement means ($d = 1.18\text{–}1.60$); therefore no weak core check is invented for C4, and C4's primary vulnerabilities are recorded here as `unresolved_threats`.
