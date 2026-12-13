# Shortlist: xiang-2025-ps

Built from the three design memos alone (`protocol/proposals/memo_a.md`, `memo_b.md`, `memo_c.md`). Proposals are cited as A1–A5, B1–B5 and C1–C5 in memo order; focal claims as F-C1 to F-C4 to keep them apart from memo C's proposals. Page and line references are the memos' own (PDF pages; `statistical_analysis.R` = SA, `plot_figures.R` = PF).

## Outcome

Fifteen full proposals reduce to **eight kept checks** (S1–S8). Seven proposals merge into three checks, five are kept singly (two of them trimmed), and three are cut (A2, A3, and the fixed-margin half of C5).

| Proposal | Target | Disposition |
|---|---|---|
| A1 Integrate the choice lottery | F-C3 | Merged into **S1** |
| B3 Sampling family with tie-break diagnostic | F-C3 | Merged into **S1** |
| C3 50% cut-off thresholding and k family | F-C3 | Merged into **S1** |
| B1 Replication Bayes factor | F-C1 | Kept as **S2** |
| C5 Directional prior and d = −0.20 equivalence | F-C1 | Cell A merged into **S2** (same assumption); Cell B cut |
| A4 Colour preference vs. response to the final draw | F-C1, F-C2 | Merged into **S3** |
| B4 Common vs. colour-symmetric decomposition | F-C1, F-C2 | Merged into **S3** |
| C1 Base-rate-invariant contrast | F-C1, F-C2 | Merged into **S3** |
| B2 Bayes factor for Exp 3 vs. Exp 1a | F-C4(b) | Kept as **S4** |
| C4 Stimulus-matched Exp 3 vs. Exp 1a | F-C4(b) | Kept as **S5** |
| A5 Order-statistic median intervals | F-C2, F-C4 | Kept as **S6**, two-sample cell dropped |
| B5 Two-lines test of the U-shape | SC1 | Kept as **S7** |
| C2 Streak-length dependence | F-C1, F-C2, F-C4 | Kept as **S8**, trimmed to two cells |
| A2 Contribution of eight-rare-ball trials | SC6 | Cut |
| A3 Leverage of extreme reports | F-C1, F-C4 | Cut |

## Kept checks

### S1. Reconstructing point predictions from probability judgements (F-C3)

**Merges A1, B3, C3.** All three change the same link: how a probability judgement is mapped to a predicted choice, and how the random part of that mapping is handled.

**Evidence.**
- The thresholding test resolves every judgement equal to the ground truth with one random draw (SA:77–80) on a seed path shared with earlier MCMC calls (SA:5, 40, 61). `thr2_60_bf10` = 2.097 (p. 9) is a single draw with no Monte Carlo error.
- The paper describes thresholding as "effectively drawing an infinite number of samples" (p. 4). The sampling rule in PF:88–102 has repeat probability p^k / [p^k + (1 − p)^k], whose limit cuts at 50%, whereas SA:77 cuts at the ground truth (60% or 40% in Experiment 2). All three memos derive this independently.
- The claim covers "sampling from the probability judgments" in general (pp. 1, 10, 12), yet only the thresholding model is tested statistically. k = 5 (and 2, 10, 20) is judged by eye; k = 1, probability matching, is not examined.

**Components carried into the plan.**
1. Tie-lottery adequacy on the paper's exact rule (A1; B3's cell D0; C3's replicates).
2. The 50% limit as the k = ∞ member of the family (B3, C3; noted by A1).
3. The finite-k grid, k ∈ {1, 2, 5, 10, 20} (B3; C3 without 20; A1 as a visual diagnostic).

The k = 1 cell also serves as the direct between-format contrast that memo A's scan item 12 asks for (a difference in significance is not a test of a format difference).

**Provisional specification.** One check, outcome-blind, `same_estimand`, core. Replicated Bernoulli draws are scored (the model group then carries the same binary-choice noise as the observed group, and the paper's two-sample test is unchanged). A1's integrated expectation is kept as a deterministic cross-check that does not share the Monte Carlo approximation.

**Contested, for the plan.**
- *Scored quantity.* A1 scores the integrated expectation; B3 and C3 score the median over replicates.
- *Standing of the 50% cut-off.* C3 argues `correction` (code departs from the stated model); B3 treats it as one grid value in an `equally_defensible` family; A1 treats the ground-truth cut-off as a distinct model.
- *Leg rule.* B3 uses a family-level rule (the claim fails if any k reconstructs an experiment set); C3 takes the weakest condition under the corrected cut-off; A1 requires BF10 ≥ 10 where B3 and C3 use 3.
- *Role of the finite-k cells.* Core (B3) or diagnostic (C3, A1).

### S2. Absence of a gambler's fallacy in probability judgements: replication Bayes factor (F-C1)

**Keeps B1. C5 Cell A is the same assumption (the prior under H1) and merges here.**

**Evidence.** Absence is read from BF10 = 0.248 (Exp 1a) and 0.148 (Exp 2a-40) (pp. 4, 9) under the unstated `ttestBF` default Cauchy(0, √2/2) (SA:39, 137), a choice none of the registrations covers. The paper positions its result against Rao and Hastie (2023) (p. 8) and reanalyses their released data (SA:9–15), so "an effect of the size Rao and Hastie observed" is a defended alternative.

**Specification kept.** B1's replication Bayes factor: H0 against the posterior for δ from the Rao–Hastie bingo data. Outcome-blind, `equally_defensible`, `same_estimand`, core. C5's one-sided default-scale Bayes factor may be reported beside it as a non-leg cell that isolates directionality. C5's scales r = 0.35 and 0.20 are superseded: B1 takes the same alternative from the external data directly, where r = 0.35 was set partly from this paper's own estimates.

**Contested, for the plan.**
- Memo A holds that no informed margin or defended prior exists for this claim, and proposes no absence test.
- Whether Exp 2a-60 (BF10 = 421.9) enters the leg (C5) or is reported only (B1). This depends on whether the claim as the paper asserts it is unqualified absence or "no consistent" effect.
- Transporting a prior from a 50% generator to the Exp 2a-40 cell is an assumption of the check.

### S3. Experiment 2: common component across the two colour cells (F-C1, F-C2)

**Merges A4, B4, C1.** The three contrasts are the same quantity up to scale: A4's B equals −2 times B4's G, and C1's D equals G.

**Evidence.** Experiment 2 tests P(repeat) against 60 and against 40 in separate cells (SA:89–182; p. 9). Any stable tendency toward one colour shifts the two cells in opposite directions. In point predictions, a participant who always picks the 60% colour scores 0% in the 40% cell and 100% in the 60% cell with no response to the sequence; the printed pattern (2b-40 δ = −0.76, 2b-60 δ = −0.08) is what partial maximising would produce. In probability judgements, compression toward 50% lowers the 60% cell and raises the 40% cell (means 55.47 and 39.04, p. 9). The within-participant average of the two cell deviations removes any such offset exactly.

**Provisional specification.** G = mean of the two cell deviations per participant, tested with the paper's own pipeline, separately for Exp 2a and Exp 2b; the colour-symmetric component S is reported beside it. C1's trial-level fixed-effects estimate is kept as a cross-check for unequal cell sizes (memo C scan item 1). Blinding is `prior_informed`: two of the three memos trace the contrast to the listed prior work, and the stricter status governs the merged check.

**Cut from the merged check.** C1's Exp 1a and 1b colour-balanced cells: terminal colour is random within participant in 50/50 sequences, so a red bias already cancels in expectation (memo B, T3). C1's d = 0.20 margins: see the C5 Cell B cut.

**Contested, for the plan.** Standing, estimand relation and role.
- C1: `correction`, `same_estimand`, core, on the algebraic proof that the per-cell benchmark rejects for a maximiser with no sequential dependence.
- A4: `equally_defensible`, `changed_estimand`, separate (the registration measures calibration; the contrast measures sensitivity to the final colour).
- B4: `equally_defensible`, `diagnostic`, separate (the per-colour tests are preregistered, #183381).
- Provisional position: separate. It becomes core only if the plan can complete the `correction` argument from the paper's own definition of the fallacy, most plausibly for the Exp 2b point-prediction cell, where a 40% benchmark presupposes probability matching.

### S4. Exp 3 vs. Exp 1a under the paper's own Bayesian test (F-C4(b))

**Keeps B2.**

**Evidence.** The contrast rests on one two-sample Wilcoxon p = .025 (SA:214–218; p. 10), is not in registration #182280, and is the only inferential contrast without the Bayes factor the paper adds elsewhere. It carries "clearly sensitive" (p. 11).

**Specification kept.** Two-sample `ttestBF` on the same participant means, default scale, as in SA:85. Outcome-blind, `equally_defensible`, core. Memo B flags that the check moves to `changed_estimand`, separate, if the rank-shift and mean-difference estimands are judged distinct.

### S5. Exp 3 vs. Exp 1a with stimulus composition held fixed (F-C4(b))

**Keeps C4; absorbs memo B's unranked streak-standardised diagnostic (T15) and memo A's scan items 6 and 15.**

**Evidence.** Exp 3 has 12 of 18 trials at streak 1 against about 9 of 18 under IID sequences, about twice the share of streaks 4–7, and no streak 8 (p. 10; `Exp3.html`:42–72). A difference in 18-trial means can arise from the mix of sequences with identical judgements per sequence. If sensitivity is learned from exposure, the gap should grow across trials.

**Provisional specification.** Primary cell: C4's Cell 2, which reweights each Exp 3 participant's streak-wise means to the Exp 1a streak distribution and keeps the original two-sample test (one change). Cross-check and diagnostic cells: Cell 1 (trial-level regression on streak and colour count, cluster-robust), Cell 3 (the 46 exact sequences, gated on overlap) and Cell 4 (trial-order interaction). The margin of half the unadjusted difference is a same-sample descriptive benchmark and is flagged as such. Outcome-blind.

**Contested, for the plan.** C4 argues `correction`, `same_estimand`, core. Memo B treats the standardisation as a diagnostic. Provisional position: separate, because reweighting changes the contrast, and the stimulus mix may be the mechanism the paper itself names, in which case the adjusted contrast isolates a mechanism. The paper's wording of the claim settles this. The cohort and date difference stays untestable under either reading.

### S6. Distribution-free intervals for the medians the paper names (F-C2, F-C4(a))

**Keeps A5, minus its two-sample cell.**

**Evidence.** The paper reads its Wilcoxon tests as statements about medians (pp. 4, 9, 10). Signed ranks depend on magnitudes: A5 gives a three-point distribution with median zero and systematically positive ranks, so the test does not address an unrestricted median. Discrete responses, a point mass at the benchmark (memo C scan item 5) and the authors' own skew concerns make the gap live. The paper uses the mean–median gap to discount effects, so whether the point-prediction effects are properties of the typical participant bears on the contrast between formats.

**Specification kept.** Order-statistic intervals for the participant median in Exp 1b, Exp 2b-40 (Exp 2b-60 descriptive) and Exp 3, with the Wilcoxon interval width as reference.

**Dropped cell.** The Exp 3 vs. Exp 1a median difference. Its union-bound interval (two 97.5% intervals, opposite endpoints) has little power on a p = .025 contrast and would return an uninformative label almost regardless of the truth; the choice of test for that contrast is covered by S4.

**Contested, for the plan.**
- Standing: A5 argues `correction`, core, for the literal median claims. Memo B judges the Wilcoxon-estimand issue unable to flip Z = −5.56 or −7.57. If the focal claims are location claims and not median claims, the check is `equally_defensible`.
- Blinding: A5 declares `outcome_blind`, but memos B and C note that a commentary listed in `intake/prior_knowledge.md` makes a related median point. The plan must check this; a `prior_informed` check stays core only with `correction` standing.

### S7. Two-lines test of the Exp 1b U-shape (SC1, separate)

**Keeps B5.**

**Evidence.** The U-shape is inferred from a positive quadratic term (SA:69; Table 1, 1.58 [0.82, 2.32]), which convex monotone relations also produce (Simonsohn, 2018; Lind & Mehlum, 2010). The upper arm rests on about 3% of trials, entered as single-trial cells (SA:64–68). The paper uses the U as qualitative evidence against representativeness (p. 12). Memo A (scan item 10) and memo C (scan item 8) raise the same threat.

**Specification kept.** B5 as written: `correction`, `diagnostic`, separate, `prior_informed`. For the plan: the breakpoint is set from the anchor's quadratic vertex, where Simonsohn's procedure sets it from a flexible fit; the rule must be locked before any fit is read.

### S8. Streak-conditioned gambler's fallacy (F-C1, F-C2, F-C4; separate)

**Keeps C2, trimmed.** A minority proposal, kept because the threat is consequential and has no defect of fact, logic or feasibility.

**Evidence.** The paper defines the fallacy as expecting reversal after a run (p. 1), but every focal test averages all 18 trials. About half of IID trials, and two thirds of Exp 3 trials, end in a streak of 1. The only streak models the memos identify in the code are for Exp 1b and Exp 3 (SA:64–72, 221–227), which leaves Exp 1a and 2a without one; the plan confirms this against the script.

**Trim.** Two cells per experiment: the paper's own pipeline restricted to streak ≥ 2 (C2's Cell C, using the S3 contrast in Experiment 2), and the linear streak slope with cluster-robust errors (Cell A). Cell B (streak ≥ 2 against streak 1) is cut as a third variant of the same choice with a comparator that is itself a post-reversal state. The "half the Exp 3 slope" margin is cut as a same-sample benchmark. `prior_informed`, `equally_defensible`, `changed_estimand`; separate is mandatory under that combination.

## Cut

- **A2, contribution of eight-rare-ball trials (SC6).** The outcome is fixed by design arithmetic: about 2,700 × 0.4^8 ≈ 1.8 such trials are expected, which bounds their contribution far below half of the Exp 2b-40 deficit. A check whose result cannot differ has no discriminating power. The bound can be stated under SC6 without a run.
- **A3, leverage of extreme reports (F-C1, F-C4).** By its own standing (`stress_test`) it cannot alter a label, and outside one Exp 3 cell it locks no reading. Ordering participants by outcome makes each count a worst-case bound. The load-bearing use of the outlier account, discounting Exp 2a-60, is tested with a locked rule by S3. Recorded below as a threat without a dedicated check.
- **C5 Cell B, equivalence at d = −0.20 (F-C1).** Cohen's small-effect benchmark is generic and not justified for this construct and scale; the rubric excludes margins of this kind. Memo A makes the same objection. Memo B's small-telescopes margin addresses the same assumption as S2 and stays unrun for that reason.

## From the threat scans

**Promoted into the shortlist.** No scan item needed promotion as a new check. Three were absorbed into kept checks: memo B's T15 (streak-standardised contrast) into S5, memo A's item 12 (format difference never tested directly) into S1's k = 1 cell, and memo C's item 1 (unequal cell sizes) into S3's trial-level cross-check.

**High-consequence items without a dedicated check.**
- *Outlier attribution* (memo A item 3; memo C item 3). The paper discounts Exp 2a-60 and Exp 3 as driven by a few participants. S3 and S6 bear on it; no check quantifies concentration after the A3 cut.
- *Unscreened response quality with no exclusions* (memo C item 3). Not promoted: constant responding at the base rate is the calibrated answer in the probability tasks, so no response-pattern filter separates inattention from correct belief, and the timing and attention records are unreleased. Unresolved threat for F-C1.
- *SC2, absence of curvature in Exp 3.* No informed margin or prior for a quadratic slope (memos A and C). Untested.
- *Untestable from the release* (all three memos): cohort and date differences behind every between-experiment comparison; no participant with both formats; dropout and failed uploads before saving; unincentivised slider with a hidden start at 60; Supplemental Fig. S1 and the cited external records.

**Lower-consequence items left uncovered.** SC4's normality test on trial rows (all memos agree it is inconsequential); multiplicity across cells (cannot flip a claim; memo B T11); terminal-colour balance of the designed sequences (memo B T3, low plausibility; S5's exact-sequence cell absorbs it if run); the always-negative Z from `qnorm(p/2)` (a reproduction note: direction is taken from the responses).

**Coverage by level.**
- *Level 1, data processing:* tie handling (S1) and unequal cell sizes (S3) are covered inside checks; leverage and response quality have no dedicated check; selection before saving is untestable.
- *Level 2, analytical good practice:* covered by S1 (simulation adequacy, code against Methods), S2 (prior for absence), S4 (evidence standard), S6 (rank test against the stated median) and S7 (quadratic as a shape test).
- *Level 3, alignment of test and theory:* covered by S1 (mapping family), S3 (benchmark confound), S5 (composition) and S8 (construct dilution); cohort confounds and the belief-to-report link are untestable.

## Unresolved disagreements carried to the plan

1. S1: scored quantity, standing of the 50% cut-off, leg rule and evidence threshold.
2. S2: whether any absence test is defensible (memo A dissents) and how Exp 2a-60 enters.
3. S3: `correction` and core (memo C) against separate (memos A and B); blinding status.
4. S5: `correction` and core (memo C) against diagnostic (memo B).
5. S6: `correction` against `equally_defensible`; blinding status.
6. A3's cut leaves the outlier attribution without a quantified check.
