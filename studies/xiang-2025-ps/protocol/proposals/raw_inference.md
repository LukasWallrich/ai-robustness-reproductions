# Design memo: xiang-2025-ps, threat scan and proposed checks

Pages are PDF pages of `intake/paper.pdf`. Code lines refer to `dossier/code_static/Code/statistical_analysis.R` (SA) and `plot_figures.R` (PF) unless stated otherwise. No study data were opened or run. All quantities below come from the paper, the code, the preregistrations or the schema summary.

## Part 1. Three-level threat scan (before narrowing)

### Level 1: data processing

**T1. C3, tie-breaking in the thresholding model.** SA:77–80 maps each probability judgement to 0 or 100 at the ground truth. Any judgement exactly equal to the ground truth gets one random draw. That draw uses the global seed path (SA:5), which earlier `posterior()` MCMC calls (SA:40, 61) also consume. On a 101-point slider, answers exactly at the base rate (50, 60 or 40) are plausible and possibly frequent. `thr2_60_bf10` = 2.097 (p. 9) is therefore one Monte Carlo draw without a recorded Monte Carlo error. Testable; folded into Check 3 as a diagnostic cell.

**T2. SC1, aggregation and leverage.** The Exp 1b mixed model is fitted to participant × streak cell means (SA:64–72). A cell with one trial (value 0 or 100) gets the same weight as a cell with nine trials. Under p = .5, P(streak ≥ 6) = (1/2)^5 ≈ 3.1%, so about 84 of the 2,700 Exp 1b trials inform the upturn that makes the "U". The vertex of the printed fit is 15.85 / (2 × 1.58) ≈ 5.0 (Table 1, p. 8). Testable; Check 5 has a trial-level cross-check cell.

**T3. C4(b), terminal-colour composition × colour-specific response bias.** The slider always asks for P(RED). Its thumb is hidden and starts at 60 (`Exp1a.html`:97, `Exp3.html`:115). A constant tendency to over- or under-report red adds +c to P(repeat) on red-terminal trials and −c on blue-terminal trials. That bias cancels in IID sequences, where the terminal colour is random. It does not cancel if the 46 designed RH sequences (schema summary) are unbalanced in terminal colour. Testable by averaging within terminal colour. Prior plausibility is low and the bias is unlikely to be large, so it is not proposed.

**T4. C1 and C2 (Exp 2), unequal cell sizes.** The number of trials per colour cell is Binomial(18, .6) or Binomial(18, .4). About 3% of participants (≈ 5) have three or fewer trials in the 40% cell. Their noisy cell means are candidates for the "outliers" invoked on p. 9. The rank tests already resist such points, so this is unlikely to flip a claim. Not proposed.

**T5. SC4, normality motivation computed on the wrong unit.** The Rao–Hastie "D = 0.13" test (p. 4) runs on 1,008 trial rows (SA:15), not on the 56 participant means shown in Fig. 3. It is inconsequential, because every later pretest also rejects normality and the pipeline is preregistered. Not proposed.

### Level 2: analytical good practice and inference

**T6. C1, absence inferred from non-significance plus BF10 < 1.** Exp 1a and Exp 2a-40 are read as evidence for no effect ("four times more likely under the null", p. 4; "six times", p. 9). The prior is not reported. The code uses the `ttestBF` default Cauchy(0, √2/2) on δ (SA:39, 137), which puts much of its mass on effects far larger than the δ̂ = −0.11 and −0.08 observed. The alternative that matters for the paper's argument is a gambler's fallacy of the size Rao and Hastie reported, and that alternative was never tested. → Check 1.

**T7. C4(b), the between-experiment contrast rests on one p = .025.** The Exp 3 vs. Exp 1a comparison (SA:214–218; p. 10) is not preregistered (#182280 covers only the one-sample test). It is the only contrast in the paper reported without the Bayes factor the authors added "so that we could evaluate the evidence" (p. 4). The Discussion nonetheless says participants were "clearly sensitive" (p. 11). → Check 2.

**T8. C1 and C2, two-stage test selection and the Wilcoxon estimand.** A Lilliefors pretest selects the Wilcoxon signed-rank test. That test concerns symmetry about μ (a pseudo-median), not "the median" named in the text, and `wilcox.test` drops participants exactly at the benchmark. Standalone normality pretests are theatre here. Dropping zeros cannot flip Z = −5.56 (1b) or Z = −7.57 (2b-40). It would only make C1's null cells easier to reject. A published commentary listed in `intake/prior_knowledge.md` (Banki & Simonsohn) makes a related point about the median versus the shares of participants above and below the benchmark. That is noted here and not proposed.

**T9. SC1, a quadratic coefficient used as a test of a U-shape.** SA:69 and Table 1 test the U through a positive quadratic term. A positive quadratic term is also produced by convex monotone relations, so it does not establish a U (Simonsohn, 2018, *AMPPS*; Lind & Mehlum, 2010, *Oxford Bulletin of Economics and Statistics*). The paper uses the U as qualitative evidence against the representativeness model (p. 12). → Check 5.

**T10. C3, the thresholding model is mislabelled, and its Monte Carlo noise is unquantified.** The paper calls the thresholding model "effectively drawing an infinite number of samples" (p. 4). The sampling rule in PF:88–102 draws Bernoulli(x) samples until one option leads by k. As k → ∞ it converges to a threshold at x = 50%, not at the ground truth used in SA:77. For Exp 1 the two coincide. For Exp 2 (`thr2_60_*`, `thr2_40_*`) the statistically tested model is not the limit of the stated sampling family, which is a code-versus-Methods discrepancy. → Check 3, together with T1.

**T11. C1, multiplicity across cells.** C1's absence pattern comes from two of three probability cells, with no correction. A correction would only make the significant 2a-60 cell harder to reject, and its p < .001 survives Holm. It cannot flip the claim. Not proposed.

### Level 3: alignment of test and theory

**T12. C1 (Exp 2a), colour-symmetric distortions masquerade as or mask a gambler's fallacy.** Compression of judgements toward 50% (conservatism, which the paper cites on p. 12), colour-mirror errors when reporting P(RED), and slider anchoring are all symmetric about 50%. They push the 60% cell down and the 40% cell up. Each per-colour test therefore mixes the gambler's fallacy with compression. From the printed means (55.47 and 39.04, p. 9), a = −4.53 and b = −0.96 per colour, giving a colour-symmetric component (a − b)/2 ≈ −1.8 pp (compression) and a common component (a + b)/2 ≈ −2.7 pp (gambler's-fallacy-like). The paper dismisses conservatism only as an explanation of the gap between response formats (p. 12), not within Exp 2a. → Check 4.

**T13. C2 (Exp 2b), maximising registers as a gambler's fallacy.** A participant who always picks the 60% colour scores 0% repeat in the 40% cell, which counts as a gambler's fallacy, and 100% in the 60% cell, which counts as the opposite. The printed pattern, 2b-40 δ = −0.76 against 2b-60 δ = −0.08 (p. 9), is what partial maximising plus a smaller common gambler's fallacy would produce. → Check 4.

**T14. C3, the functional form and direction of the probability-to-choice mapping.** The abstract claims that point predictions "could not be reconstructed by sampling from the probability judgments" (p. 1). The paper tests k = 5 (and k = 2, 10, 20 only visually in Fig. S1, which is absent from the packet) plus a mislabelled k = ∞. It omits k = 1, single-sample probability matching (Vul et al., 2014, which the paper cites on p. 4). Under k = 1 the expected point prediction equals the probability judgement, so this is the most direct reconstruction. Direction matters too. "Originates at the decision stage" requires point predictions to show more gambler's fallacy than the mapped judgements. Yet `thr2_60_delta` = +0.27 [0.05, 0.50] (p. 9) shows less. → Check 3.

**T15. C4(b), composition and cohort confounds in the Exp 3 vs. Exp 1a contrast.** Exp 3 has 12 of 18 trials ending in streak length 1, compared with about 9 of 18 expected under IID sequences (p. 10). Exp 3 and Exp 1a also ran on different dates (prereg #181203 and #182280). A difference in mean P(repeat) can arise from a different mix of streak lengths with the same streak-wise judgements. That would not show "sensitivity to non-IID statistics". The composition part is testable with a streak-standardised contrast, a diagnostic I did not rank among the five. The cohort part is untestable.

**Coverage note.** All three levels have testable consequential threats. The level 1 threats are mostly lower in consequence; T1 and T2 are covered inside Checks 3 and 5. Untestable from the released files are the following. Participant attention, timing, demographics and comprehension-check retries have no released logs (schema summary, "Source records outside the release"). The cohort and date differences behind every between-experiment comparison (C3; C4(b); the implied C1–C2 contrast) cannot be tested. Nor can the question of whether reported probabilities reflect internal beliefs, which the authors raise themselves on p. 12. The Rao–Hastie unknown-rate data cited on p. 12 and Supplemental Fig. S1 are not released.

---

## Part 2. Proposed checks

Five checks follow. Checks 1 and 2 address level 2 directly. Check 3 combines a level 3 functional-form threat with a level 2 simulation-adequacy diagnostic. Check 4 is a level 3 diagnostic. Check 5 is a level 2 test-validity check on a consequential secondary claim. Every check first reruns the original specification in the original code as its anchor. Packages are taken from `env/packages.json`: BayesFactor 0.9.12-4.7, nortest 1.0-4, tidyverse 2.0.0 (dplyr 1.1.4), brms 2.22.0 with rstan 2.32.7, posterior 1.6.1, clubSandwich 0.6.0, boot 1.3-31 and base `stats`.

### Check 1. Replication Bayes factor for C1's absence cells

- **Claim and targets.** C1. `e1a_bf10`, `e1a_delta`(`_lo`, `_hi`) and `e2a40_bf10`, `e2a40_delta`(`_lo`, `_hi`). `e2a60_*` is reported but not in the leg.
- **Threat and evidence.** T6. Absence is asserted from BF10 = 0.248 (Exp 1a) and 0.148 (Exp 2a-40) under an unstated prior (pp. 4, 9). The default Cauchy(0, √2/2) comes from `ttestBF(..., mu = 0)` (SA:39, 137). The paper frames its contribution against Rao and Hastie's (2023) gambler's fallacy in probability judgements: "Our findings contrast with those of Rao and Hastie (2023), who found a small gambler's fallacy in probability judgments" (p. 8). It reanalyses that dataset itself (Fig. 3; SA:9–15). The defended alternative is therefore "an effect of the size Rao and Hastie observed", not a diffuse Cauchy.
- **Single change.** Replace the Cauchy(0, √2/2) prior on δ under H1 with the posterior for δ from the Rao–Hastie bingo50 data. This is the replication Bayes factor of Verhagen and Wagenmakers (2014, *JEP: General*), with H0: δ = 0 against Hr: δ ~ p(δ | Rao–Hastie data).
- **Full effective specification.**
  - *Original data.* `RH2023_study2A.csv`, `generator == "bingo"` (56 participants, 1,008 rows). Take participant means of `prediction_recode` minus 50, exactly as SA:9–14 renames them. Compute t_o and n_o = 56, df = 55.
  - *Posterior for δ.* Start from a flat prior on δ, so that p(δ | t_o) ∝ dt(t_o, 55, ncp = δ√56).
  - *Replication likelihood.* Use the same participant-level deviation vectors as SA:39 (Exp 1a, n = 150) and SA:137 (Exp 2a-40, n as in the data): t_r, df = n_r − 1.
  - *Bayes factor.* BF_r0 = ∫ dt(t_r, df_r, δ√n_r) p(δ | t_o) dδ ÷ dt(t_r, df_r, 0), with BF0r = 1 / BF_r0. The test is two-sided in form; the Rao–Hastie posterior supplies the direction.
  - *Nuisance terms.* σ is handled through the t statistic, as in Verhagen and Wagenmakers. There are no covariates or exclusions. Participant aggregation is identical to the original.
  - *Integration.* A fixed grid on δ ∈ [−4, 4] with step 1e-4, with the posterior normalised on the grid.
  - *Anchor.* Rerun the original `ttestBF` for both cells (default rscale "medium") and `posterior(iterations = 10000)` after `set.seed(246)`.
- **Cells compared.** Anchor default-prior BF01 against replication BF0r, for Exp 1a and Exp 2a-40, with 2a-60 reported. The posterior mean and SD of δ from the Rao–Hastie data are reported so that readers can see the alternative.
- **Standing: `equally_defensible`.** The default prior is a recognised convention. The replication prior is the recommended way to ask whether a replication supports the original effect or the null. Neither is invalid, and the paper's verbal reading is correct given its prior. Role: core.
- **Estimand relation: `same_estimand`.** The same population, participant-level contrast against the ground truth, and standardised δ scale. Only the prior under H1 changes.
- **Rule.** Rubric 2, "Bayes factor for the claimed hypothesis", where the claimed hypothesis is H0.
  - `claimed` is the paper's printed evidence level for each cell: 1/0.248 = 4.03 (Exp 1a) and 1/0.148 = 6.76 (Exp 2a-40).
  - `moderate` = 3 (Lee & Wagenmakers, 2013, evidence categories).
  - The cell **holds** if BF0r ≥ `claimed`, is **weakened_smaller** if 3 ≤ BF0r < `claimed`, **does_not_hold** if BF0r ≤ 1/3, and is **indeterminate** otherwise.
  - The leg takes the weaker of the two cells. No margin is estimated from the replication data; the prior comes from an external, previously published dataset.
- **Gates and fallbacks.**
  - Gate: grid and adaptive quadrature (`stats::integrate`) agree within 1% relative, and posterior mass beyond ±4 is below 1e-6.
  - Fallback: if either fails on the completed run, widen the grid to [−8, 8] with step 1e-5.
  - Stability: if the Rao–Hastie t-statistic posterior is degenerate (posterior SD < 0.01), report it and mark the cell indeterminate.
  - The transport of a 50%-generator prior to the Exp 2a-40 cell is a stated assumption; the scope sentence notes it.
- **Packages.** base `stats`, dplyr, BayesFactor (anchor).
- **What a sceptic concludes.**
  - *Holds:* IID probability judgements favour "no effect" over an effect of Rao–Hastie size. C1 withstands the most relevant alternative, though not smaller effects.
  - *Weakened_smaller:* the evidence still favours the null, but less strongly than claimed.
  - *Does_not_hold:* the data favour a Rao–Hastie-sized gambler's fallacy, and the "four times more likely under the null" reading was produced by a diffuse prior. C1 becomes Fragile.
  - *Indeterminate:* Exp 1a cannot distinguish zero from the Rao–Hastie effect, so it is not evidence of absence.
- **Duration.** Under a minute.
- **Blinding.** Outcome-blind. The check is not derived from `intake/prior_knowledge.md`.

### Check 2. The paper's own Bayesian test for the Exp 3 vs. Exp 1a contrast

- **Claim and targets.** C4, part (b). `e3vs1a_wsr_z`, `e3vs1a_wsr_p`, `e3vs1a_wsr_r`. A new two-sample BF10 and δ are reported beside them.
- **Threat and evidence.** T7. The contrast is not preregistered and rests on p = .025 alone (p. 10; SA:214–218). It carries "participants were clearly sensitive to this difference" (p. 11) and the General Discussion's deception warning (p. 12). Every other inferential contrast in the paper, including the two-sample thresholding comparisons (SA:85, 185, 189), is paired with `ttestBF`. In this n range, p values between .01 and .05 often correspond to BF10 below 3 (Wetzels et al., 2011, *Perspectives on Psychological Science*).
- **Single change.** Evaluate the contrast with the paper's own Bayesian two-sample t test in place of the two-sample Wilcoxon p value.
- **Full effective specification.**
  - `ttestBF(x = Exp 3 participant means, y = Exp 1a participant means, paired = FALSE, rscale = "medium")`. These are the same objects as SA:214–215: `rh_replication$repetition` and `dat_prob_50$repetition`.
  - Equal-variance two-sample model, the BayesFactor default, as used in SA:85.
  - `posterior(iterations = 10000)` after `set.seed(246)` for the δ median and 95% CrI.
  - There are no covariates or exclusions.
  - Anchor: rerun SA:214–218, giving Z, p and r.
- **Cells compared.** Anchor Wilcoxon (Z, p, r) against BF10 with δ [CrI]. A Welch t test is reported descriptively only.
- **Standing: `equally_defensible`.** Applying the paper's own declared evidence standard to the one contrast where it was omitted is a reporting choice, not an error. Role: core.
- **Estimand relation: `same_estimand`.** The same two samples and the same Exp 3 vs. Exp 1a location contrast. The scale is the standardised mean difference, which the paper treats everywhere else as the Bayesian counterpart of its Wilcoxon contrast. If the cull judges the rank-shift and mean-difference estimands distinct, this check should be reclassified as `changed_estimand`, separate.
- **Rule.** Rubric 2, "Bayes factor for the claimed hypothesis" (H1: the two experiments differ, with Exp 3 lower).
  - `claimed` = `moderate` = 3. The paper printed no BF, and "clearly" is read as at least moderate evidence. The weakened_smaller band is therefore empty, and this is stated.
  - The cell **holds** if BF10 ≥ 3 with δ̂ < 0, **does_not_hold** if BF10 ≤ 1/3 or δ̂ > 0 with BF10 ≥ 3, and is **indeterminate** otherwise.
- **Gates and fallbacks.** The BF is analytic. Gate on the posterior: δ-chain ESS ≥ 400 (`posterior::ess_bulk`); if it fails, rerun with `iterations = 50000`, same seed.
- **Packages.** BayesFactor, posterior, dplyr.
- **What a sceptic concludes.**
  - *Holds:* the difference is supported by the paper's own Bayesian standard.
  - *Indeterminate (likely):* "clearly sensitive" overstates the evidence for a difference between IID and RH sequences, so C4(b) is Qualified. Part (a), the one-sample Exp 3 effect (BF10 = 273.6), is untouched.
  - *Does_not_hold:* the data favour no difference between the experiments.
- **Not tested.** The date and cohort confound (T15) is untestable. The streak-composition confound is a separate diagnostic.
- **Duration.** Under a minute.
- **Blinding.** Outcome-blind.

### Check 3. Reconstructing point predictions across the full sampling family, with a Monte Carlo adequacy diagnostic

- **Claim and targets.** C3. `thr1_bf10`, `thr1_delta`(`_lo`, `_hi`), `thr2_60_bf10`, `thr2_60_delta`(`_lo`, `_hi`), `thr2_40_bf10`, `thr2_40_delta`(`_lo`, `_hi`).
- **Threat and evidence.**
  - T14: the claim covers "sampling from the probability judgments" in general (pp. 1, 10, 12). The only statistical test is the thresholding model, and the sampling models with k = 5 (and 2, 10, 20) are judged visually (pp. 4, 9). k = 1 is never examined.
  - T10: the thresholding model at the ground truth (SA:77) is not the k → ∞ limit of `decision_rule` (PF:88–102), which thresholds at 50%.
  - T1: the Exp 2 thresholding results come from one stochastic tie-break draw (SA:79–80).
- **Single change.** The mapping parameter k of the paper's own sampling rule. Probability judgement x = `repetition`/100 maps to a repeat prediction with probability π_k(x) = 1 / (1 + ((1 − x)/x)^k). This is the exact absorption probability of `decision_rule` with barrier k: π(0) = 0, π(1) = 1, π_k(.5) = .5. For k = ∞, π = 1[x > .5] + .5·1[x = .5].
- **Grid.** k ∈ {1, 2, 5, 10, 20, ∞}, crossed with three conditions (Exp 1a→1b at 50%, Exp 2a→2b at 60%, Exp 2a→2b at 40%), giving 18 specifications. This is one targeted multiverse within the 64-specification limit.
- **Full effective specification.**
  - For each probability trial in Exp 1a and 2a, draw y ~ Bernoulli(π_k(x)) × 100.
  - Average y within `group_by(subject, ground_truth)`, as SA:81–83 does.
  - Compare with the observed point-prediction participant means (`dat_point_50`, `dat_point_60`, `dat_point_40`) using `ttestBF(x = observed, y = model)`: two-sample, equal variance, rscale "medium". These are exactly the calls in SA:85, 185 and 189.
  - Simulated binary outputs, rather than their expectations, are kept so that the model group carries the same per-trial binomial noise as the observed 0/100 point predictions, as in the original comparison.
  - M = 500 replicates per cell, with `set.seed(10000 + m)`. The cell statistic is the median BF10 across replicates. The raw mean difference (observed − model, pp) and its sign are reported for every cell. δ [CrI] comes from `posterior(iterations = 10000)` for the replicate with the median BF.
  - There are no covariates or exclusions.
- **Cells compared.** The anchor is the original thresholding test with seed path 246 (SA:75–86, 184–190). The 18 grid cells sit beside it. For Exp 1, k = ∞ matches the anchor specification except for the random-number path. For Exp 2, the paper's threshold at the ground truth and the threshold at 50% are both shown.
- **Diagnostic cell D0 (simulation adequacy, Level 2).** Rerun the paper's exact thresholding rule (threshold at the ground truth; ties drawn with probability equal to the ground truth) with 1,000 tie-break seeds (`set.seed(20000 + m)`). For `thr1`, `thr2_60` and `thr2_40`, report:
  - the share of trials that are ties;
  - the BF10 median and 2.5–97.5% range across seeds;
  - the share of seeds with BF10 < 1 and BF10 < 3.

  D0 does not enter the leg. It tells Axis A whether the printed `thr2_60_bf10` = 2.097 is a stable quantity or a single draw from a wide distribution.
- **Standing: `equally_defensible`.** k is a free parameter of the paper's own model. The paper chose k = 5 by citation (Zhu et al., 2024) and itself cites single-sample decisions (Vul et al., 2014; p. 4). Correcting the k = ∞ cell to the 50% threshold repairs a code-versus-Methods discrepancy. It is bundled here as one value on the grid rather than as a separate correction, because the claim concerns the family as a whole. Role: core.
- **Estimand relation: `same_estimand`.** The difference between observed point-prediction P(repeat) and model-generated P(repeat), on the same 0–100 scale, with the same two-sample BF test.
- **Rule.** Rubric 2, "Bayes factor for the claimed hypothesis" (H1: mismatch), with `claimed` = `moderate` = 3. The paper itself read 2.097 as a mismatch, so its 60% cell would sit in the indeterminate band under this rule; this is stated.
  - For each experiment set E (Exp 1 = {50}; Exp 2 = {60, 40}) and each k:
    - "reconstructed" if the median BF10 ≤ 1/3 in every condition of E;
    - "mismatched" if the median BF10 ≥ 3 in at least one condition of E;
    - "unresolved" otherwise.
  - The leg **does_not_hold** if any (E, k) is reconstructed, **holds** if every (E, k) is mismatched, and is **indeterminate** otherwise.
  - Requiring one k to fit both Exp 2 conditions gives two constraints for one parameter, which limits the forking path over k. For Exp 1, a single-condition fit is one constraint for one parameter, and the scope sentence must say so.
  - Separately, as a locked diagnostic reading, mismatching cells in which observed P(repeat) lies above the model are reported as running against "originates at the decision stage" (T14).
- **Gates and fallbacks.**
  - Backend gate: before the run, the closed-form π_k must match `decision_rule` simulation (10^5 draws) at x ∈ {.3, .5, .6} for k ∈ {1, 2, 5} within 0.005.
  - Monte Carlo gate: if the 95% percentile bootstrap CI of a cell's median BF10 (2,000 resamples of the M replicates, `set.seed(3)`) straddles 1/3 or 3, rerun that cell with M = 5,000. If it still straddles, the cell counts as unresolved.
  - Cross-check: for k = 5, 20 replicates using the paper's own `decision_rule` must give cell-mean model P(repeat) within 3 Monte Carlo SE of the closed-form run.
- **Packages.** BayesFactor, dplyr, boot, base `stats`.
- **What a sceptic concludes.**
  - *Does_not_hold:* a member of the paper's own sampling family reproduces point-prediction P(repeat) from probability judgements, with positive evidence for equality. The abstract's "could not be reconstructed" fails for that experiment set, and the decision-stage inference loses its main empirical support. If it happens, it is most likely at a small k in Exp 2. There, modest amplification of the 2a judgements (means 55.47 and 39.04) away from 50% could bring them close to the 2b point predictions, which lie near 60% in the 60% cell and well below 40% in the 40% cell. C3 becomes Fragile.
  - *Holds:* the mismatch survives the whole family, including both boundaries, and C3 withstands the mapping threat.
  - *Indeterminate:* the data do not discriminate for some k.
  - In every case, D0 shows whether the paper's 60% result was stable.
- **Not tested.** Whether Exp 1a/2a and 1b/2b participants are exchangeable (separate cohorts, between-experiment comparison). Mappings outside the sampling family, which the authors acknowledge on p. 12. Streak-wise profiles, which the paper compares visually; this check uses the paper's own mean-level statistic.
- **Duration.** About 5–10 minutes, plus the anchor rerun of the full original script with its two `brm` fits (about 10 minutes).
- **Blinding.** Outcome-blind. The check is not derived from `intake/prior_knowledge.md`. Two listed reanalyses propose alternative models linking the formats; neither is a k-family check.

### Check 4. Separating a common gambler's fallacy from colour-symmetric distortion in Exp 2 (diagnostic)

- **Claims and targets.** C1 (Exp 2a: `e2a60_*`, `e2a40_*`, `e2a60_mean`, `e2a40_mean`) and C2 (Exp 2b: `e2b60_*`, `e2b40_*`). Diagnostic; no leg.
- **Threat and evidence.**
  - T12: compression toward 50%, colour-mirror errors and slider anchoring are antisymmetric about 50%. They give a < 0 and b > 0 in Exp 2a.
  - T13: maximising gives a > 0 and b < 0 in Exp 2b.
  - Printed values (p. 9) are consistent with both. The paper attributes the 2a-60 effect to "a small percentage of outliers" without testing an alternative.
- **Single change.** Replace the two per-colour tests with their within-participant decomposition. For each participant i, a_i = (mean P(repeat), trials ending in the 60% colour) − 60 and b_i = (same, 40% colour) − 40. These are the same per-participant cell means as SA:89–93 and 115–119 for 2a, and SA:141–145 and 163–167 for 2b, joined by `subject`. Then G_i = (a_i + b_i)/2 is the common, gambler's-fallacy component, and S_i = (a_i − b_i)/2 is the colour-symmetric component (compression if negative, maximising if positive). Any distortion antisymmetric about 50% cancels exactly in G.
- **Full effective specification.**
  - Use the paper's pipeline on G and S, separately for Exp 2a and 2b: `lillie.test`; `wilcox.test(mu = 0, two.sided)` with Z = qnorm(p/2) and r = |Z|/√n; and `ttestBF(mu = 0)` with rscale "medium" plus `posterior(iterations = 10000)` after `set.seed(246)`.
  - Participants lacking either cell are excluded from this diagnostic only, and the count is reported (expected 0–1).
  - Equal weighting of the two colours, which is needed for the exact cancellation.
- **Cells compared.** The anchor per-colour results (a and b tests, reproduced) against G and S tests, for 2a and for 2b.
- **Standing: `equally_defensible`.** The per-colour analysis is preregistered (#183381) and legitimate. The decomposition isolates a mechanism. Role: separate.
- **Estimand relation: `diagnostic`.** A different contrast, the average of the two colour cells, that isolates the gambler's fallacy from symmetric distortion.
- **Locked reading.**
  - "Gambler's fallacy present net of symmetric distortion" if the Wilcoxon p < .05 with a negative location *and* BF10 ≥ 3.
  - "Absent" if BF10 ≤ 1/3.
  - "Inconclusive" otherwise.
  - S is read the same way, as compression in Exp 2a and maximising in Exp 2b.
- **Gates.** The posterior δ-chain bulk ESS must be ≥ 400; otherwise rerun with 50,000 iterations, same seed. The anchor a and b means must reproduce `e2a60_mean` and `e2a40_mean`; otherwise the join is wrong, so stop and inspect.
- **Packages.** nortest, BayesFactor, posterior, dplyr.
- **What a sceptic concludes.**
  - *G present in 2a:* the Exp 2a probability judgements do show a gambler's fallacy once compression is removed. The 2a-60 result is not outlier noise, and the 2a-40 null is masked by compression. The C1 reading of Exp 2a, "not consistently", should then be narrowed.
  - *G absent in 2a:* this supports the paper's reading of Exp 2a.
  - *G present in 2b:* C2's Exp 2b evidence is a gambler's fallacy and not merely maximising.
  - *G absent and S positive in 2b:* the 2b-40 "gambler's fallacy" is maximising, and C2 then rests on Exp 1b alone.
  - The check does not alter any label.
- **Duration.** Under a minute.
- **Blinding.** Outcome-blind. It uses printed means only for motivation.

### Check 5. Two-lines test of the Exp 1b U-shape (secondary claim SC1)

- **Claim.** SC1 (`intake/claims.md`). Table 1, Exp 1b quadratic term 1.58 [0.82, 2.32]. This is a secondary claim, and the check is `separate`. SC1 bears on the paper's argument that the representativeness heuristic fails "not even qualitatively (the U-shape in Experiment 1b)" (p. 12).
- **Threat and evidence.** T9 and T2. A positive quadratic coefficient does not establish a U (Simonsohn, 2018; Lind & Mehlum, 2010). The upper arm of the fitted curve beyond the vertex at ≈ 5.0 rests on about 3% of trials, aggregated into single-trial cells (SA:64–68).
- **Single change.** Replace the quadratic specification by two lines joined at a breakpoint x_c (Simonsohn, 2018), keeping the original data aggregation, likelihood, software, priors and random-effects logic.
- **Full effective specification.**
  - Anchor: SA:69–72. `brm(repetition ~ 1 + I(streak^2) + streak + (1 + I(streak^2) + streak | subject), data = dat_point_50_streak, iter = 4000, seed = 1)`, with brms defaults: Gaussian likelihood, 4 chains, warmup 2,000, flat priors on b, default student_t priors on the intercept, SDs and σ, and an LKJ(1) prior on correlations.
  - Alternative: `brm(repetition ~ 1 + xlow + xhigh + high + (1 + xlow + xhigh | subject), same data, iter = 4000, seed = 1, same defaults)`, where
    - xlow = (streak − x_c)·1[streak < x_c],
    - xhigh = (streak − x_c)·1[streak ≥ x_c],
    - high = 1[streak ≥ x_c].
  - x_c is locked as the integer nearest the vertex −b_lin/(2·b_quad) of the anchor refit (5 if Table 1 reproduces).
  - Sensitivity cells: x_c − 1 and x_c + 1, reported only.
  - Cross-check cell (changed weighting, reported beside): the same two-lines formula at trial level (2,700 Exp 1b trials), estimated by OLS with CR2 cluster-robust SEs by `subject` and Satterthwaite df (`clubSandwich::coef_test`).
- **Cells compared.** The anchor quadratic term against the xlow and xhigh slopes at x_c, with the ±1 and trial-level cells reported beside them.
- **Standing: `correction`.** The quadratic coefficient is an invalid test of a U-shaped relation (Simonsohn, 2018; Lind & Mehlum, 2010). The mixed quadratic model itself is preregistered (#181203, item 8); the U-shape inference drawn from it is the defect. Role: `separate`, because SC1 is secondary.
- **Estimand relation: `diagnostic`.** It tests the shape claim, not a focal estimand.
- **Rule** (Rubric 2 directional, with δ = 0 because no margin is defended for a shape claim):
  - SC1 **holds** if the 95% CrI of the xlow slope lies below 0 and that of the xhigh slope lies above 0;
  - **does_not_hold** if the xhigh slope's upper bound is below 0, meaning reversal predictions keep increasing with streak length;
  - **indeterminate** otherwise, for example when the upper-arm CrI includes 0.
- **Gates and fallbacks.**
  - Gates: R-hat ≤ 1.01, bulk and tail ESS ≥ 400, zero divergences (`posterior`, `rstan::check_hmc_diagnostics`).
  - Fallback, triggered by a failed gate on a completed fit: refit with `control = list(adapt_delta = 0.99)`, iter = 8000, same seed.
  - If the refit still fails, the cell is indeterminate.
  - The anchor must reproduce the Table 1 posterior means within Rubric 2's iterative tolerance before the alternative is read.
- **Packages.** brms, rstan, posterior, clubSandwich, dplyr.
- **What a sceptic concludes.**
  - *Holds:* the U is real and the representativeness-model argument keeps this support.
  - *Indeterminate:* the upturn at long streaks is not established. The "not even qualitatively" argument against representativeness (p. 12) loses its specific evidence.
  - *Does_not_hold:* reversal predictions rise monotonically with streak length, which is the qualitative pattern a representativeness account predicts.
  - The check does not alter any focal label.
- **Duration.** About 15–30 minutes (three brms fits plus the anchor).
- **Blinding.** `prior_informed`, with origin `prior_knowledge`. The I4R report listed in `intake/prior_knowledge.md` (van den Berg et al., 2026) describes increasing reversal expectations with streak length, which raised the priority of this check. The method comes from Simonsohn (2018). Under Rubric 1 a `prior_informed` correction may be core, but it is `separate` here because SC1 is secondary.

### Considered and not proposed

- **Small-telescopes equivalence test for C1.** This would use a margin d33 from the n = 56 Rao–Hastie study (Simonsohn, 2015). It addresses the same absence assumption as Check 1, and only one equally defensible check per assumption may be core.
- **One-sided default-prior Bayes factor for C1.** A prior variant of Check 1 that cannot change the verbal reading (BF10 ≈ 0.25 roughly doubles at most).
- **Pratt zero-handling for the Wilcoxon tests.** Theatre at Z = −5.56 and −7.57, and only able to strengthen rejections in C1's cells.
- **Share-above/below (sign) analysis.** Prior-informed (Banki & Simonsohn), and it overlaps the location question already covered.
- **Streak-composition-standardised Exp 3 vs. Exp 1a diagnostic (T15) and terminal-colour balance (T3).** Worth running as diagnostics if the cull has room. Each is a single standardisation of the existing contrast.

STATUS: ok
