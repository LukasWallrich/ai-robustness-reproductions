# Shortlist: Schenk, Müller & Keiser (2024), Step 2B

Built from the three proposal memos alone (`protocol/proposals/memo_a.md`, `memo_b.md`, `memo_c.md`). No other packet file was opened and nothing was run on study data. All three memos state that every proposal is `outcome_blind`.

Proposal labels: `MA-1` to `MA-5` are memo A's Checks 1–5, `MB-A` to `MB-E` are memo B's Checks A–E, and `MC-1` to `MC-5` are memo C's checks 1–5. `C1`–`C4` always mean the focal claims and `SC1`–`SC7` the secondary claims. Page references are journal pages as the memos give them (PDF page = journal page − 988); "R" lines refer to the screened script; "schema" is `dossier/schema_summary.md` as cited by the memos.

## 1. Outcome

Fifteen full proposals reduce to nine shortlist items. Four items merge duplicate proposals, memo A's Check 4 is split across three items (S4, S5, S7), one proposal is cut, and three components of kept proposals are cut.

| Item | What it tests | Claims | Proposals | Decision |
|---|---|---|---|---|
| S1 | Dependence among ratings of the same vignette profile and deck | C1, C2 | MA-1, MB-A, MC-3 | Merge, keep |
| S2 | Equivalence test of the absence claims, including the pooled-name contrast for H3 | C3, C4 | MA-3, MB-B | Merge, keep; memo C's objection to any margin carried as dissent |
| S3 | Agent-specific effects: C1 scope across performance cells, corrected test of SC3, C1 on common support | C1, SC1, SC3, SC4 | MA-2, MB-D, MC-4 | Merge, keep (three legs) |
| S4 | First-exposure agent contrast (joint evaluation and carryover) | C1 (C2 descriptive) | MB-C, MA-4 cell 4B | Merge, keep; lagged-attribute model cut |
| S5 | Within-respondent identification | C1, C2 | MA-4 cell 4A | Keep, with an identification concern for the plan to settle |
| S6 | Ordinal model for the bounded 7-point outcome | C1, C2 | MA-5 | Keep, trimmed; memo B's objection carried as dissent |
| S7 | Respondent-level imputation of schooling and income | C1, C2 | MC-1 (plus the covariate-free cell in MA-4) | Keep; flip plausibility disputed |
| S8 | Excluding speeders and straightliners | C3, C4 (C2 reported) | MB-E | Keep (separate) |
| S9 | Ordering of status and performance effects with joint uncertainty | SC4, SC5, SC6 | MC-5 | Keep (separate) |
| — | Leave-one-deck-out leverage on the AI ranking effect | C2 | MC-2 | Cut |

Every open focal claim retains at least one candidate core leg: C1 and C2 through S1 (and S5, S6, S7 if they survive screening), C3 and C4 through S2. If the plan adopts memo C's position that no equivalence margin is defensible, C3 and C4 would have no core check.

## 2. Shortlist items

### S1. Dependence by vignette profile and deck (merge MA-1, MB-A, MC-3; keep)

**Threat.** M1 and M2 include only a respondent intercept `(1 | rowid)` (R 145–165). Each of the 132 profiles belongs to exactly one of 22 decks and is rated by all 23–28 respondents of that deck (schema). Any profile-specific deviation, including interactions the additive model omits, is therefore shared by about 26 ratings, and the respondent-only standard error is too small for contrasts between profiles.

**Evidence the memos give.**
- The authors drop the deck level because its ICC is 0.006, below a 0.05 rule of thumb (p. 1001). That rule concerns deck means, not profiles, and ignores cluster size: about 158 rows per deck gives a design effect near 1.9 even at that ICC (MB). Two profiles in a deck can have shared errors of opposite sign that cancel in the deck mean but add in a rank contrast (MC).
- Table 3 documents omitted interactions: the bias slope is −1.74 for humans and −0.77 for AI, and the diagnosis slope reverses sign (p. 1003).
- C2 is b = 0.20, SE 0.09 (t ≈ 2.2). A profile variance near 0.1 would raise the SE to about 0.13 (MB); a profile correlation of 0.05 gives a design effect near 2.25 (MA). C1 (b = 1.17, SE 0.07) is expected to hold.

**What the three proposals share.** Fixed effects, data, coding and REML as in the anchor; C1 (`t3_m1_human_*`) and C2 (`t3_m2_orgstatus_*`) as core targets; `same_estimand`; directional rule with the descriptive half-anchor benchmark.

**Differences the plan must settle.**
- *Estimator.* MA and MB make crossed random intercepts `(1 | rowid) + (1 | deck_nr) + (1 | profile)` primary, with a deck-clustered CR2 variance (`clubSandwich`, Satterthwaite df, 22 clusters) as a cross-check. MC proposes the CR2 variance alone, on the unchanged point fits.
- *Standing.* MA and MB: `correction` (Judd, Westfall & Kenny 2012; Abadie et al. 2023), with MB naming `equally_defensible` as the fallback if inference conditional on the 132 fixed profiles is judged legitimate. MC: `equally_defensible`, because conditional independence given the exact texts is defensible and the ICC cannot choose between the two.
- *Cell logic.* MA takes the weaker label of the two cells. MB takes the label from the crossed model and reports CR2 beside it.
- *Degrees of freedom.* MA and MB pool with the mean Satterthwaite df across imputations; MC uses the minimum. MB adds an anchor cell pooled with the same df, to separate the df convention from the variance change.
- *Singular fits.* MA drops the deck term when its variance is zero and falls back to CR2 when the profile variance is also zero. MB treats a zero variance component as a valid result.
- *Secondary reporting.* MA also reports updated SEs for the C3 and C4 coefficients; S2 uses these as a sensitivity cell.

**Facts to verify in the plan.** The number of AI profiles is "about 48" in MA and "about 44" in MB. MB's gate (132 profiles, one deck each, 23–28 ratings each) settles this.

### S2. Equivalence test for the absence claims (merge MA-3, MB-B; keep)

**Threat.** C3 ("no differences were found between computer programs and AI") and C4 ("neither anthropomorphic nor gender framing had an effect") rest on p > 0.05 and a statement that the study could detect f² = 0.02 (pp. 989, 1001, 1007–1008). No equivalence test is reported. H3 concerns any human name against a serial number, yet the paper tests serial number against the female name and male against serial number (R 161–168; F = 0.4674), never serial number against the pooled names.

**Evidence the memos give.** Back-of-envelope 90% intervals from Table 3 M2 are about [−0.31, +0.05] for serial number against female, [−0.23, +0.13] for male against female and [−0.05, +0.26] for pooled names against serial number (MA). These reach effects as large as the status effect the paper treats as meaningful (0.20). In M1 the computer-program coefficient has SE 0.06.

**What the two proposals share.** Unchanged anchor M1 and M2; TOST at α = 0.05 per side (90% interval); `correction` standing (Altman & Bland 1995; Lakens 2017; Lakens, Scheel & Isager 2018); `same_estimand`; core for C3 and C4; C3 judged on `ent_cp` in M1; C4 a conjunction that takes the weakest label across its contrasts; a rerun under S1's variance structure reported as sensitivity.

**Differences the plan must settle.**
- *Margin.* MA fixes |d| = 0.10 SD of the outcome (about 0.19 scale points), from Funder & Ozer (2019) and from the paper's own defence of the 0.20 status effect as "sociologically and practically highly relevant" (pp. 1007, 1009). MB fixes f² = 0.02, the paper's stated detectable effect, mapped to the raw scale by a locked formula (expected 0.45–0.55 points), and reports ±0.20 as a descriptive line only. The two margins differ by a factor of about 2.5 and will plausibly give different labels for C4.
- *Scale.* MA tests the standardised effect and needs the joint uncertainty of the coefficient and the outcome SD (delta method with a bootstrap cross-check, seed 20240927). MB tests on the raw scale and needs none of this.
- *Contrast set for C4.* MA: male − female and pooled names − serial number. MB adds serial number − female and male − serial number, the two contrasts the paper prints.

**Dissent carried forward (memo C).** No supplied source justifies a smallest consequential rating difference for these manipulations. The power value on p. 1001 is not a practical threshold on this scale, and neither the observed ranking effect nor a half-anchor benchmark can supply one. MC would report estimates and intervals for C3 and C4 with no equivalence verdict and no core check. The plan must either defend one margin against this or adopt MC's position.

**Component cut.** MA's companion Bayes factors (normal prior with SD 0.20, sensitivity priors, half-normal variants). Reason: the prior scale is no better justified than the margin it accompanies, and a second verdict path on the same contrasts adds analyst choices without testing a different threat.

### S3. Agent-specific effects of the vignette dimensions (merge MA-2, MB-D, MC-4; keep)

**Threat.** M1 forces every dimension effect to be equal across AI, computer programs and humans, although the stratified models show they are not: bias −1.74 (human) against −0.77 (AI), negative outcome −1.36 against −1.12, diagnosis +0.39 against −0.49, recruitment +0.50 against 0.00, order +0.08 against −0.03 (Table 3, p. 1003). The human × serial-number cell does not exist (p. 1000), so M1 estimates the human contrast at named agents and borrows framing slopes from the machine agents. Only 132 of 384 profiles are used, so omitted interactions can project onto main effects (MC).

The item has three legs. All use one pooled model in which the dimensions may differ by agent, with the four binary dimensions recoded from 1/2 to 0/1.

**Leg (a): C1's scope across performance cells (MA cell 2C, MB leg D2, MC-4).** The paper claims humans are preferred "irrespective of the outcome and the compliance with ethical standards" (p. 1006) and "regardless of their actual performance" (p. 989). The larger human penalties for bias and negative outcomes mean the advantage narrows where performance is worst; the claim needs it not to vanish there. All three memos treat this as `changed_estimand` and reported beside C1 without changing its label (MB and MC: `equally_defensible`, separate).
- *Model.* MA and MB use the fully agent-interacted model and linear contrasts. MC replaces the entity and performance terms with one factor for the observed entity × outcome × transparency × bias cells and keeps other terms additive.
- *Contrasts.* MA: human − AI in four outcome × bias regimes, overall and within each situation (12 cells). MB: the least favourable cell (negative, biased, opaque) as primary, plus biased-only and negative-only. MC: all eight outcome × transparency × bias triples, for human − AI and human − computer program (16 contrasts).
- *Rule.* MB: directional rule with the half-anchor benchmark. MC: a judgement rule with zero as the boundary and Bonferroni-adjusted simultaneous intervals over 16 contrasts. MA: flag any cell whose interval reaches zero.

**Leg (b): corrected test of SC3 (MA cell 2B, MB leg D1).** SC3 says the ranking effect is consistent across agents. Its support is the M5 interaction terms and an AIC of 13,131 against 13,136 (p. 1005).
- The AICs come from default REML fits with different fixed effects (R 145–153, 192–201), which are not comparable (Pinheiro & Bates 2000). Both memos call this an error and propose an ML refit.
- M5 adds only entity × status and leaves the other dimensions common. Under it the human status slope is 0.20 + 0.26 = 0.46, whereas the human-only model M4 gives 0.22.
- The 1/2 coding (R 107–109) puts the M5 agent main effects at a status level that does not exist, which is why M5 prints Agent: Human 0.77 (0.22) where M1 prints 1.17 (0.07). Focal slopes are unaffected.
- *Differences.* MA uses a pooled likelihood-ratio test (`mitml`, D3, D1 as fallback) and reads the result as vindicating or failing SC3. MB uses the authors' pooled Wald machinery (`carEx::linearHypothesis`), reports agent-specific status slopes with intervals and ML AICs for two model pairs, and assigns no label because SC3 is an absence-of-heterogeneity claim with no defensible margin. Both treat the leg as separate.

**Leg (c): C1 on common support under the interacted model (MA cell 2A only).** MA proposes the human − AI contrast averaged over the balanced overlapping support as a core `correction` leg for C1, with the computer-program contrast reported for C3. Neither MB nor MC gives the interacted model any core role. Kept as a candidate cell; the plan must decide whether a shift in a contrast of 1.17 with SE 0.07 could plausibly change C1's label, and whether "inferior" standing for additive pooling is defensible.

**Fact to verify in the plan.** The paper labels the interaction model inconsistently (the memos write "M5/M6" and "M5/'M6'").

### S4. First-exposure agent contrast (merge MB-C, MA-4 cell 4B; keep)

**Threat.** Each respondent rates AI, computer-program and human agents on the same tasks, so the human advantage may partly reflect side-by-side contrast or guessing the hypothesis. Vignettes come in three situation blocks of two consecutive vignettes (pp. 1000–1001). The authors probed only linear order interactions (R 272–306; p. 1001), and the human-only model shows an order effect of +0.08 (SE 0.03).

**Carried forward.**
- *Primary cell (MB-C, MA 4B-ii):* ratings at `vignette_order == 1` only, one per respondent (578 rows), OLS with the M1 fixed effects minus the order term. MB clusters by deck with CR2 because first-position profiles repeat within decks; MA uses HC2 without respondent controls. MB gates on at least 100 AI and 100 human rows.
- *Secondary cell (MA 4B-ii):* first vignette of each situation pair (positions 1, 3, 5; about 1,734 rows in M1).
- *C2 at first exposure:* MA proposes it; about 210 AI rows make it descriptive at best.
- Standing and relation as both memos give them: `equally_defensible`, `changed_estimand`, separate, reported beside C1.

**Component cut.** MA cell 4B-i, the model with position dummies, six lagged-attribute terms and second-in-pair interactions. Reason: many terms with no pre-specified decision rule, and the position subsets answer the same question more directly.

### S5. Within-respondent identification (MA-4 cell 4A; keep, concern flagged)

**Threat as MA states it.** The random-intercept model pools within- and between-respondent variation. Respondents rate on average only 2.18 AI vignettes, so in M2 many have no within-person variation in ranking. MA proposes a Mundlak within–between model on the observed data without respondent controls, takes the within slope as a core `equally_defensible`, `same_estimand` leg for C1 and C2, and tests within = between. Because respondent controls drop out, the estimate is also free of the imputation fault in S7.

**Concern the plan must settle before adopting.** MB, MC and the schema as cited agree that every respondent in a deck rates the same six profiles. Respondent means of the vignette predictors are then deck constants, which has three consequences:
- The within slope equals a deck-fixed-effects estimate.
- The between leg rests on 22 deck means with a dozen predictors, and in M1 the mean of `vignette_order` is 3.5 for everyone, so the within = between test is weak or unidentified.
- For C2 the within estimate uses only decks whose AI profiles differ in ranking, with about two AI profiles per deck. A loss of precision would be foreseeable from the design and would not show that C2 is fragile.

The plan should check the deck structure in the schema and decide whether a deck-fixed-effects cell is an informative core alternative, a separate diagnostic, or not run. MA's gate (at least 100 respondents with within-person variation in ranking) is carried.

### S6. Ordinal model for the bounded outcome (MA-5; keep, trimmed)

**Threat.** The outcome is a single 7-point item with 17.91% of ratings at 1 and 8.68% at 7 (schema). AI and computer-program vignettes sit about 1.2 points nearer the floor than human vignettes. A linear model can distort a borderline slope such as C2 and comparisons of slopes across agents (Liddell & Kruschke 2018).

**Carried forward.** MA's cell 5A: a cumulative link mixed model (`ordinal::clmm`, logit, flexible thresholds, respondent intercept) with the anchor fixed effects, mapped back to the 1–7 scale as an average marginal difference in expected rating, so the contrast stays `same_estimand`; `equally_defensible`; candidate core leg for C1 and C2; simulation seed 20240927. Also carried: the latent-scale entity × bias term as a diagnostic for S3 leg (a), because it shows whether the smaller AI bias penalty reflects floor compression.

**Trimmed.** The probit duplicate of the marginal difference and the latent standardised effects for all four claims. Reason: they repeat the same test on another link or scale and multiply cells.

**Dissent carried forward (memo B).** Under randomisation the linear mean difference is consistent for the mean-rating estimand; an ordinal model changes efficiency and scale, not validity, and is unlikely to decide C2. MB lists it as considered and not run. MC records the floor as a threat but proposes no check.

### S7. Respondent-level imputation (MC-1; keep, flip plausibility disputed)

**Threat.** `mice` runs on the long file of 3,468 vignette rows with the default predictor matrix (R 35–49), so a respondent's missing income or schooling is imputed separately for each of their six rows. Imputed income differs within 559 of 5,780 respondent–imputation groups and schooling within 17 (schema). 56 respondents lack income, two lack schooling and one rating is missing (MC).

**Carried forward.** MC's repair: collapse to one record per respondent, draw each missing field once per completion by predictive mean matching (seeds 24000 + j, five donors, the 520 respondents observed on both fields as donors), copy the draw to all six rows, recompute equivalised income and refit M1 and M2. MC classes this as core, `correction`, `same_estimand`, on the ground that within-person variation in a respondent-level scalar is a provable error even if slopes barely move.

**Alternative implementation (from MA-4).** A covariate-free model on the observed data removes the imputed controls altogether and is valid under randomisation. It has far fewer analyst choices than a new imputation model.

**Dispute the plan must settle.** MB judges the fault unlikely to flip any focal claim: the controls are balanced across the randomised dimensions and income has a coefficient of 0.00. MB also calls dropping the controls uninformative in a randomised design. MA flags the fault as relevant to borderline C2. The plan decides whether either implementation passes the screens and, if so, which.

### S8. Excluding speeders and straightliners (MB-E; keep)

**Threat.** The paper reports no attention, speeding or straightlining screen. Vignette page time ranges from 2.874 s to 1,321.06 s with skewness 7.06 (schema), against a reported mean of about 80 s for vignettes of 100–130 words (p. 1000). Careless ratings pull every contrast towards zero, which favours the two absence claims. The authors' own check enters raw seconds linearly (R 234–267), which long pauses can dominate.

**Carried forward.** MB's cells: a page-relative speed index after Leiner (2019) with a locked cutoff of 2.0; straightlining across six ratings despite varying outcome and bias; and their union. Flagged respondents are dropped with all six rows. C3 and C4 are judged by S2's rule and margin, C2 by the directional rule. `changed_estimand`, separate, never a correction, because exclusion conditions on behaviour after treatment. MB's timer-validity gate is carried: the codebook suggests the timer may refer to the introduction page.

**Dependencies and caveats.** The item needs S2's margin; if the plan adopts no margin, only estimates and intervals can be reported. MC notes that no validated reading cutoff is supplied, and MA notes that speeder exclusions are diagnostic or `changed_estimand`. Both are consistent with MB's separate role.

### S9. Ordering of status and performance effects (MC-5; keep)

**Threat.** The paper interprets relative importance from the ordering of point estimates (pp. 1002, 1005–1006, 1008): the human advantage against the outcome and bias penalties and "more than twice" the transparency effect (SC4), performance against ranking for AI (SC5), and the additive comparison of performance with agent and ranking (SC6). The human advantage exceeds the outcome penalty by 0.07 points (1.17 against 1.10). The script tests other coefficient differences but not these (R 145–168).

**Carried forward.** MC's seven signed linear contrasts on the unchanged M1 and M2 fits, pooled with the full covariance, with Bonferroni simultaneous intervals over the seven gaps and a judgement rule with zero as the boundary. `equally_defensible`, diagnostic, separate; targets are documented secondary claims and carry no focal verdict weight. Only memo C proposes it; no memo objects.

## 3. Cut

**MC-2, leave-one-deck-out leverage on C2.** Proposed as a separate stress test: 22 refits of M2, each without one deck, with stability defined as all 22 deletions holding. Cut for three reasons.
- With the anchor at t ≈ 2.2, removing one deck in 22 will often move the lower bound across zero through lost precision alone, so the "all 22 hold" rule mostly restates that C2 is borderline.
- The informative quantity, the shift in the point estimate, has no non-arbitrary threshold (memo B's reason for not proposing it).
- The inferential consequence of deck leverage is already in S1: a deck-clustered variance with 22 clusters widens when one deck carries the estimate.

MC itself notes that deletion changes profile and respondent composition together and that no deletion would change C2's label.

## 4. Threat-scan items outside the full proposals

**Promoted into the shortlist.** None beyond the items already in full proposals. Three scan items are absorbed by kept items and recorded here so they are not lost:
- *1/2 coding of the binary dimensions* (MA scan 3, MB scan 2, MC scan 10): handled by the 0/1 recode in S3, with MB's gate that the recoded M1 reproduces every anchor slope.
- *H3 tested against the wrong contrast* (MA scan 10, MB scan 14, MC scan 12): the pooled-name contrast is part of S2.
- *Structural zero for human × serial number* (MA scan 9, MC scan 3): S3 uses a full-rank specification without that term.

**High-consequence items with no check.**
- *Manipulation confounds for C1.* Machine vignettes say "without human supervision" and human vignettes do not; humans carry professional titles and a surname (pp. 998–999). No released variable separates these (all three memos). To `unresolved_threats`.
- *No manipulation checks.* Nothing verifies that respondents perceived the ranking gap, distinguished AI from a simple program, or attributed gender to the names. A passed equivalence test in S2 could therefore not separate a true null from an unnoticed manipulation (MA, MB, MC). To `unresolved_threats`, and a required caveat on any `holds` label for C3 or C4.
- *German grammatical gender.* "Die künstliche Intelligenz" takes a feminine pronoun even for "Paul" (Fig. 1, p. 998), which dilutes the male-name cue for C4; the German texts are not released (MA, MB). To `unresolved_threats`.
- *Ranking as status or as competence and resources* (MB, MC; acknowledged by the authors, p. 1006). To `unresolved_threats` for C2.

**Considered and not promoted.**
- *Multiplicity across H1–H5* (MA scan 8, MB scan 11). C2's p of about 0.026 would not pass a Holm threshold of 0.0125. Not promoted: H5 has one designated coefficient, the adjustment moves a threshold and not the estimate, MB rates it at most equally defensible and MC specifies no adjustment across distinct focal claims. S1 already stress-tests C2's inference.
- *Moderation of the AI ranking effect by situation or performance* (MA scan 13) and *situation-specific meaning of bias within AI* (MC scan 8). Not promoted: a moderation test of an effect with t ≈ 2.2 has little power and no memo supplies a rule. The profile variance in S1 absorbs the inferential consequence.
- *Respondent random slopes* (MA scan 6, MB scan 10). Not promoted: with 578 respondents the variance contribution is negligible (MB), and the deck-clustered variance in S1 is robust to it.
- *Non-linear position effects* (MA scan 11, MC scan 9). Covered only as far as S4's position subsets.
- *Post hoc removal of non-significant controls in Table A1* (MA scan 8, MC limits). Concerns a human-only appendix model, not a focal estimate.

**Reproduction notes, not inferential threats.**
- Methods gives 3,648 judgments (p. 1000); Table 3 and the released rows give 3,468 (all three memos).
- The paper calls 3.5 the scale midpoint; the midpoint of 1–7 is 4 (MC scan 5).
- The script overwrites the same test object across M1, M2 and M3 (R 156, 168, 179), so the framing tests must be captured per model (MC).

**Other untestable limits** (to `unresolved_threats`): fixed order of dimensions in the vignette text and a single-item outcome; self-selected, young, highly educated German-speaking Prolific sample and three situations; unreleased German vignette texts, pretest records, recruitment and screening logs, design-generation records (the 99% D-efficiency claim) and original currency inputs for the PPP conversion.

## 5. Coverage by level

- **Data processing.** Covered by S7 (imputation), S8 (response quality), S6 (floor and ceiling) and the recode inside S3; deck leverage is covered only through S1's deck-clustered variance after MC-2 was cut.
- **Analytical good practice.** Covered by S1 (dependence), S3 (additivity and the REML AIC comparison) and S4 (order and carryover); multiplicity and respondent random slopes are recorded and not run.
- **Alignment of test and theory.** Covered by S2 (absence claims and the H3 contrast), S3 leg (a) (the "irrespective of performance" scope), S9 (ordering claims), S4 (joint evaluation) and S5 (within-respondent identification); the supervision, title, grammatical-gender and manipulation-check threats cannot be tested with the released data.

## 6. Cross-memo points for the plan

- **Anchor data route.** MA and MC complete the deposited `_MI.rds` slices. MB reruns `mice` from R 48–49 (seed 20, m = 10, maxit = 10). The plan must pick one and state it for every check.
- **Pooling of custom contrasts.** MB and MC use `mice::pool.scalar` with the anchor's complete-data df; MA uses Barnard–Rubin with mean Satterthwaite df where the variance model changes.
- **Convergence policy.** MA and MB allow optimiser changes as fallbacks (MB adds `allFit` with a 1e-3 agreement criterion). MC allows no statistical fallback and reports a failed cell as infeasible and `indeterminate`.
- **Shared assumptions.** S2, S3, S4, S8 and S9 keep the respondent-only variance that S1 challenges; S1 keeps the additive mean structure that S3 relaxes; every item except S5 and one implementation of S7 keeps the deposited imputations.
- **Half-anchor benchmark.** All three memos use δ = 0.5 × the rerun anchor estimate for C1 and C2 as a descriptive benchmark only, never as evidence of no meaningful effect.
