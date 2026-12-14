# Tier 1 plan: Schenk, Müller & Keiser (2024), Step 2B

Schenk, Müller & Keiser (2024), "Social Status and the Moral Acceptance of Artificial Intelligence", *Sociological Science* 11: 989–1016. Page references give the journal page and, in brackets, the PDF page of `intake/paper.pdf` (PDF = journal − 988). "R" lines refer to the screened script, "schema" to `dossier/schema_summary.md`. Shortlist items are `S1`–`S9` as in `protocol/shortlist.md`.

Eight checks are locked. All are `outcome_blind`: `intake/prior_knowledge.md` records no critique, correction, replication or reanalysis, and all ten external candidates are audited as outcome-blind. Nothing was run on study data.

## Decisions to review

1. **Profile and deck dependence (T1-01) is `equally_defensible`, not a `correction`.** Respondents were randomised individually to decks, so inference conditional on the 132 vignette texts is legitimate and the respondent-only model is then adequate. Treating profiles as a sample is equally legitimate, because the paper generalises beyond these texts. The label comes from the crossed random-effects model; the deck-clustered variance is reported beside it.
2. **The absence claims C3 and C4 have no core check and read `Untested`.** No fixed smallest effect of interest is defensible for one rating contrast. The only effect size the paper states, f² = 0.02 (p. 1001 [13]), refers to a whole-model test: with the 945 human-vignette rows, a single contrast of that size has power 0.99, whereas a joint test of 17 slopes has power 0.77, the figure the paper prints for that model. T1-02 and the C3 and C4 legs of T1-07 report estimates, 90% and 95% intervals and two descriptive benchmarks as separate legs that can read `does_not_hold` or `indeterminate`, never `holds`. This is memo C's position; memo B would use f² = 0.02 per contrast and memo A 0.10 SD.
3. **The imputation fault (S7) is tested by removing the affected respondent controls on the observed data (T1-06)**, not by building a new imputation model.
4. **Within-respondent identification (S5) is not run.** Every respondent in a deck rates the same six profiles, so the within estimate is a deck-fixed-effects estimate whose loss of precision for C2 is fixed by the design.
5. **The ordinal model (S6) is kept as a core leg for C2 only (T1-05).**
6. **No external candidate is adopted.** Each is already covered by a memo-derived check or names a limit the released data cannot test. The power figures of X-08 were recomputed and are part of the evidence for decision 2.
7. **All checks use the ten deposited imputations** (`_MI.rds`), not a rerun of `mice`.

## Conventions for every check

**Runtime.** Native R 4.3.0 with the pinned library in `env/packages.json` (`anchor_mode: "native"`, `original_lang: "r"`); no script is translated. No package is added, so nothing needs to be pinned or cold-restored before the lock; `car` 3.1-2 (T1-03) and `ucminf` 1.2.2 (T1-05) are already in the pinned library.

**Data.** `data_social_status_AI_schenk_mueller_keiser_MI.rds`, the deposited `mids` object: ten completed slices of 3,468 rows and the observed slice (`mice::complete(x, 0)`). Subsets are taken after completion (`ent_ai == 1` for M2). The four binary dimensions keep the 1/2 coding of the deposit unless a check says otherwise. Entry gate for every check: 3,468 rows and 578 respondents in M1, 1,262 rows in M2, six positions per respondent, one deck per respondent.

**Anchor.** Each check refits the original specification in the same script and compares against that rerun, never the printed value.

- M1 (R 145–148), all rows: `acceptance ~ ent_hum + ent_cp + agent_male + serialnr + status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job + gender_male + gender_other + education_years + age + hhincome + country_ger + country_swiaut + vignette_order + (1 | rowid)`.
- M2 (R 161–164), AI rows: the same without `ent_hum + ent_cp`.
- Both use `lmerTest::lmer`, REML, default `lmerControl`, no weights. Reference levels are AI, female name (Claudia), newspaper, female respondent and other region.
- Pooling uses `mice::pool` defaults: Rubin's rules, complete-data degrees of freedom (df) from the fit's residual df, Barnard–Rubin adjustment. Intervals are two-sided t intervals at 95% unless stated.

**Custom contrasts.** For a contrast vector L, each slice gives L′β̂ and L′V̂L from the full fixed-effect covariance. They are pooled with `mice::pool.scalar(Q, U, n, k)`, with `n − k` equal to the anchor's complete-data df, unless a check changes the variance model and states its own df.

**Fit gate `G-fit`** (every `lmer` fit, every slice): optimiser code 0; no lme4 convergence message other than the singular-boundary note; full column rank with no dropped term; finite estimates and standard errors. A boundary estimate of a variance component is a valid result and is reported.

**Fallback `F-opt`**, triggered when `G-fit` fails on a completed fit: refit all ten slices of that cell with `lmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 2e5))` and nothing else changed. If `G-fit` still fails, the cell is infeasible (`failed_diagnostics`) and counts as `indeterminate`.

**Gates and fallbacks.** Every acceptance gate is evaluated on a completed fit, and a fallback is triggered only when a completed primary fit fails a locked gate. The result then records `primary_gate` with `fit_completed: true`, `pass: false` and the observed failure. If the data prevent a primary fit from completing, the cell is infeasible with its cause and no fallback is used. Where two gates fail on one cell, the fallbacks apply in the order listed, `route` records the last one and `primary_gate.observed` names every failed gate. A fallback fit must pass every gate of its cell other than the one whose failure it answers; otherwise the cell is infeasible (`failed_diagnostics`).

**Seeds and iterations.** No check draws random numbers: there is no bootstrap, simulation or new imputation. Scripts call `set.seed(20240927)` once as a safeguard. An interruption is resumed with the same specification and never triggers a fallback.

**Directional margin.** No external smallest effect of interest exists for C1 or C2. δ is half the rerun anchor estimate. It is a descriptive benchmark ("below half the estimate in this sample") and never evidence of no meaningful effect.

**Durations** are for scheduling only. On synthetic data of the same size the full grid takes about six minutes without fallbacks and about ten with every fallback; T1-05 accounts for most of it.

## (a) Claims, logic, availability and coverage

### Focal claims

| Claim | Statement | Logic | Availability | Core legs |
|---|---|---|---|---|
| C1 | Using AI is judged less morally acceptable than employing a human (H1) | Holds if the human − AI contrast in M1 is positive | `open` | T1-01, T1-06 |
| C2 | AI in a top-ranked organisation is judged more acceptable than AI in a bottom-ranked one (H5) | Holds if the top − bottom contrast in M2 (AI vignettes) is positive | `open` | T1-01, T1-05, T1-06 |
| C3 | Computer programs and AI do not differ (H2 not corroborated) | Would hold if the program − AI contrast in M1 lay inside a fixed margin for a meaningful difference | `open` | None (`Untested`) |
| C4 | Neither anthropomorphic nor gender framing has an effect (H3, H4 not confirmed) | Conjunction: would hold if both the male − female name contrast and the names − serial-number contrast in M2 lay inside such a margin | `open` | None (`Untested`) |

Targets are the `targets.yaml` IDs listed per claim in `intake/claims.md`. No claim is split. C1's wording "irrespective of the outcome and the compliance with ethical standards" (p. 1006 [18]) is tested by a separate leg of T1-03 and reported beside C1.

**C3 and C4 are untested (`untested_reason`).** Both assert the absence of an effect, which can be tested only against a fixed smallest effect of interest (rubric 1, section 4). None is defensible here: the paper's f² = 0.02 is a whole-model quantity (T1-02), no cited source gives a smallest meaningful difference for a single-item rating of moral acceptability, and the printed AI ranking effect of 0.20 is an estimate from this sample. The contrasts are reported with intervals in T1-02 and T1-07 as separate legs.

C4's contrasts are taken from M2 because H3 and H4 are stated for AI. The M1 framing contrasts, which the paper also cites, are reported beside them.

### Secondary claims targeted

| Claim | Statement | Check |
|---|---|---|
| SC3 | The ranking effect is consistent across agent types (p. 1005 [17], p. 1009 [21]) | T1-03 |
| SC4 | The human advantage exceeds the outcome and bias effects and is more than twice the transparency effect (p. 1002 [14]) | T1-08 |
| SC5 | For AI, the performance effects exceed the ranking effect (p. 1005 [17]) | T1-08 |
| SC6 | Combined performance (about 2.6 points) exceeds combined status (about 1.5 points) (p. 1008 [20]) | T1-08 |

SC1, SC2 and SC7 are not targeted. The human − program contrasts are reported inside T1-03.

### Data availability

All four focal claims are `open`. The paper states no exemption, and Tables 2, 3 and A1 each have a released analytic source (schema). No dataset is restricted or exempted.

Absent from the release (schema): the full German vignette and item texts, cognitive-pretest records, recruitment and screening logs, design-generation records (the D-efficiency of 99), original currency inputs for the income conversion, and scripts for the intraclass correlation and power statements. The Methods count of 3,648 judgments (p. 1000 [12]) has no source record; the 3,468 released rows match Table 3.

### Coverage by level

| Level | Covered by | Recorded, no check |
|---|---|---|
| Data processing | T1-06 (row-wise imputation of respondent fields), T1-07 (response quality), T1-05 (floor and ceiling), the 0/1 recode in T1-03 | Deck leverage beyond T1-01's deck term and deck-clustered variance |
| Analytical good practice | T1-01 (dependence), T1-03 (additivity; REML AIC comparison), T1-04 (order and carryover) | Multiplicity across H1–H5; respondent random slopes |
| Alignment of test and theory | T1-02 (intervals for the absence claims; the H3 contrast), T1-03 (scope of "irrespective of performance"), T1-08 (ordering claims), T1-04 (joint evaluation) | Equivalence for C3 and C4 (no defensible margin); construct and manipulation threats below |

### What no check can test (`unresolved_threats`)

Each entry rules out `Robust` for its claim, so the strongest label available to C1 and C2 is `Qualified`. C3 and C4 read `Untested`; their entries are carried into the report.

- **C1.** Machine vignettes state "without human supervision"; human vignettes do not, and humans carry a professional title and surname (pp. 998–999 [10–11]). No released variable separates agent type from supervision, title and personalisation.
- **C2.** No manipulation check shows that respondents read the ranking as status and not as competence or resources, a reading the authors acknowledge (p. 1006 [18]).
- **C3.** No manipulation check shows that respondents distinguished a self-learning AI from a simple program. Similar ratings also cannot show equal status value or a shared category (p. 1007 [19]).
- **C4.** No manipulation check covers perceived gender or human-likeness of the names. The German texts are not released, and Figure 1 pairs "Paul" with "She" (p. 998 [10]), consistent with the feminine grammatical gender of "die künstliche Intelligenz". One name represents each gender. A contrast near zero therefore cannot separate a true null from an unnoticed manipulation.

Scope limits carried into every report, without a claim-level entry: one single-item outcome and a fixed order of dimensions in the text; a young, well-educated German-speaking Prolific sample and three situations (authors' caveats, pp. 1000, 1009); retrospective ratings of hypothetical deployments, which do not measure downstream standards, resources or moral standing of the agent.

## (b) Checks

### T1-01. Dependence among ratings of the same profile and deck

- **Shortlist item:** S1 (memos A, B, C). **Claims:** C1, C2. **Choice:** B1.
- **Threat.** M1 and M2 include only a respondent intercept (R 145–165). Each of the 132 profiles sits in one of 22 decks and is rated by all 23–28 respondents of that deck (schema). A profile-specific deviation, including any interaction the additive model omits, is shared by about 26 ratings. The authors drop the deck level because its intraclass correlation is 0.006 (p. 1001 [13]); that figure concerns deck means and says nothing about profiles.
- **Anchor.** M1 and M2 as above.
- **Sample.** All ten slices; 3,468 rows (M1), 1,262 rows (M2).
- **Before.** Random part `(1 | rowid)`; `mice::pool` df.
- **After.** Random part `(1 | rowid) + (1 | deck_nr) + (1 | profile)`, where `profile` is the concatenation of `situation`, `entity`, `ant_gender`, `status_high`, `outcome_neg`, `transp_yes` and `bias_yes`. Fixed effects, coding, REML and optimiser are unchanged. Each slice gives the estimate, standard error and Satterthwaite df from `lmerTest`. Pooling uses `pool.scalar` with `n − k` set to the mean Satterthwaite df of that coefficient across slices.
- **Inseparable changes.** The point estimate can move slightly because the weights change. Satterthwaite df replace the residual df.
- **Contrasts and cells.** `m1_human_crossed` (C1: `ent_hum`), `m2_status_crossed` (C2: `status_high`).
- **Reported without label weight.**
  - Deck-clustered variance on the unchanged anchor fits: `clubSandwich::vcovCR(type = "CR2", cluster = deck_nr)` with `coef_test(test = "Satterthwaite")`, pooled the same way. It does not share the normal random-effects assumption.
  - The anchor pooled with Satterthwaite df, to separate the df convention from the variance change.
  - Variance components per slice; the minimum and maximum Satterthwaite df; profile counts by agent type (48, 48 and 36 are implied by the row counts).
  - Standard errors of the C3 and C4 contrasts under the crossed model, used by T1-02's sensitivity line.
- **Software.** `lme4` 1.1-35.5, `lmerTest` 3.1-3, `mice` 3.16.0, `clubSandwich` 0.5.11.
- **Gates**, all evaluated on the completed crossed fits. `G-fit`. Structure gate: the fitted `profile` factor has exactly 132 levels, each in one deck, each with 23–28 ratings. Df gate: finite positive standard error and Satterthwaite df above 2 for the focal coefficient in every slice.
- **Fallbacks**, each triggered only by completed crossed fits failing the named gate.
  - `F-opt` (`G-fit`).
  - `F-singular` (df gate, with the deck variance below 1e-8 in every failing slice): refit all ten slices without `(1 | deck_nr)`, which is the same model at that boundary. If `G-fit` or the df gate still fails on the refit, the cell is infeasible (`failed_diagnostics`). If the df gate fails in a slice whose deck variance is not at the boundary, the cell is infeasible (`failed_diagnostics`) without a refit.
  - `F-cr2` (structure gate): the deck-clustered CR2 cell becomes the label route. It needs a finite positive standard error and Satterthwaite df above 2 in every slice; otherwise the cell is infeasible (`failed_diagnostics`).
- **Standing.** `equally_defensible`. Respondents were assigned individually to decks, so conditional on the 132 texts the respondent is the unit of assignment and respondent-level dependence suffices (the design-based reading of Abadie, Athey, Imbens & Wooldridge 2023). The paper nevertheless generalises to "using AI" beyond these texts, which favours treating profiles as sampled stimuli (Judd, Westfall & Kenny 2012). Neither source settles the matter for a designed fraction whose profiles are fixed combinations of factor levels.
- **Blinding.** `outcome_blind`. **Estimand relation.** `same_estimand`: population, contrast and scale are unchanged. **Role.** Core for C1 and C2.
- **Rule.** Directional, positive, δ = half the rerun anchor (descriptive), 95% intervals. Cell logic `all` (one cell per leg).

### T1-02. Intervals for the absence claims, without an equivalence verdict

- **Shortlist item:** S2 (contrasts from memos A and B; no verdict, as memo C holds). **Claims:** C3, C4 (both separate). **Choices:** B2, B3.
- **Threat.** C3 and C4 rest on p > 0.05 and a power statement (pp. 1001–1002, 1007–1008). No equivalence test is reported. H3 concerns any human name against a serial number, yet the paper tests serial number against the female name and male name against serial number (R 161–168), never serial number against the pooled names.
- **Anchor.** M1 and M2 unchanged, with the paper's decision rule (two-sided p ≥ 0.05).
- **Sample.** As the anchor.
- **Before.** Non-significance read as absence.
- **After.** Each contrast is reported with its pooled estimate and two-sided 90% and 95% t intervals on the 1–7 scale. Models, pooling and df are the anchor's. No equivalence test is run, because no fixed margin is available.
- **Why no margin.** The paper supports its nulls with "sufficient power to detect even very small effects of f² = 0.02 at the 5 percent level in regression models with all controls. Only the model for the human agent is very slightly underpowered with β = 0.77" (p. 1001 [13]), and says that a human model reduced to 11 parameters "offers sufficient statistical power" (note 2, p. 1010 [22]). These figures fit a joint test of all slopes and do not fit a test of one contrast. Noncentral-F power at α = 0.05 and f² = 0.02 with the 945 human-vignette rows (noncentrality 945 × 0.02, denominator df 945 − u − 1) is:

  | Tested slopes u | Power |
  |---|---|
  | 1 (one contrast) | 0.991 |
  | 11 (reduced human model) | 0.850 |
  | 15 (slopes of the human model, R 181–183) | 0.796 |
  | 17 | 0.770 |

  A single contrast would be amply powered in every model, and removing four controls would leave its power unchanged. The paper's f² = 0.02 is therefore a whole-model effect size and states nothing about the smallest meaningful difference in one contrast. Converted to one contrast it would allow roughly half a scale point (memo B's estimate), more than twice the printed AI ranking effect of 0.20 (Table 3). No cited source supplies a margin for this construct and scale, so none is locked and the absence claims stay untested (rubric 1, section 4).
- **Contrasts and cells.**
  - `m1_cp_vs_ai` (C3): `ent_cp` in M1.
  - `m2_male_vs_female` (C4, H4): `agent_male` in M2.
  - `m2_names_vs_serial` (C4, H3): ½ · `agent_male` − `serialnr` in M2, the mean of the two names minus the serial number.

  Each cell stores the 95% interval as `alternative.ci`; the 90% interval and the benchmark lines are further typed fields.
- **Cell logic.** C3: its one cell. C4: `all`, because the claim is a conjunction over the two constructs it names.
- **Reported without label weight.**
  - The two contrasts the paper prints (serial number − female; male − serial number) and the M1 versions of both C4 contrasts. They are linear combinations of the same two parameters.
  - Two descriptive lines per contrast: whether the 90% interval lies inside ±0.20 points (the printed AI ranking effect, estimated from this sample) and inside ±0.10 SD of the observed ratings (Funder & Ozer 2019). Neither is an equivalence verdict.
  - Every cell again with T1-01's crossed-model standard errors, to show the assumption this check shares with the anchor.
- **Software.** `lme4`, `lmerTest`, `mice`.
- **Gates.** `G-fit` on the anchor fits; finite pooled df.
- **Fallbacks.** `F-opt`.
- **Standing.** `correction`. A non-significant test does not establish absence (Altman & Bland 1995), and an absence claim needs an equivalence test against a fixed margin (Lakens 2017; Lakens, Scheel & Isager 2018). The correction removes an unsupported inference; without a margin it cannot supply the missing test.
- **Blinding.** `outcome_blind`. **Estimand relation.** `diagnostic`: the contrasts are the claims' own, but without a margin the leg shows what the data exclude and cannot evaluate absence. **Role.** Separate for C3 and C4 (`separate_reason`: no fixed smallest effect of interest is defensible, so the leg cannot test the absence claim).
- **Rule.** Judgement, locked text for each cell: "`does_not_hold` if the pooled 95% interval of the contrast excludes zero. Otherwise `indeterminate`: the claim asserts the absence of an effect, and no fixed margin for a meaningful difference is available, so an interval that includes zero cannot support `holds`. The estimate, its 90% and 95% intervals and the two descriptive benchmark lines are reported with either label." It is not executable because the equivalence rule needs a fixed margin and the directional rule tests a signed claim.
- **Reading.** `indeterminate` means the data neither contradict the claim nor establish it; the intervals show which differences remain compatible with the data. `does_not_hold` is reported beside the claim as evidence against it. Neither changes the claim label, which is `Untested`.

### T1-03. Agent-specific effects of the vignette dimensions

- **Shortlist item:** S3 legs (a) and (b) (memos A, B, C). **Claims:** C1 (scope, separate), SC3. **Choices:** B5 (leg a), B4 (leg b).
- **Threat.** M1 forces every dimension effect to be equal across agents, although the stratified models differ: bias −1.74 (human) against −0.77 (AI), negative outcome −1.36 against −1.12 (Table 3, p. 1003 [15]). The claim that humans are preferred "irrespective of the outcome and the compliance with ethical standards" (p. 1006 [18]) needs a positive contrast in every performance cell, which an additive model assumes and cannot test. SC3 rests on two interaction terms and an AIC of 13,131 against 13,136 (p. 1005 [17]); those AICs come from REML fits with different fixed effects (R 145–153, 192–201), which are not comparable.
- **Anchor.** M1 (leg a). M1 and the interaction model of R 192–196 (leg b). The paper calls that model M5 in the text and heads its Table 3 column "M6: All".
- **Sample.** All ten slices, 3,468 rows.
- **Before.** One common slope per dimension (M1); status-by-agent terms only (M5); mean REML AIC.
- **After.** The four binaries are recoded to 0/1 (`x − 1`), an exact reparameterisation. One pooled model lets every vignette dimension differ by agent:

  `acceptance ~ (ent_hum + ent_cp) * (status01 + agent_male + outcome01 + transp01 + bias01 + sit_med + sit_job) + serialnr + ent_cp:serialnr + gender_male + gender_other + education_years + age + hhincome + country_ger + country_swiaut + vignette_order + (1 | rowid)`

  The `ent_hum:serialnr` term is structurally empty and omitted. Respondent controls, order and the random intercept stay common, as in M1. Estimates use REML; AIC comparisons use `REML = FALSE`.
- **Leg (a), C1 scope: contrasts and cells.** For each combination of outcome o, transparency t and bias b (0/1), the human − AI difference averaged with equal weights over the three situations, the two names and the two ranking levels:

  β(`ent_hum`) + ½β(`ent_hum:status01`) + ½β(`ent_hum:agent_male`) + ⅓β(`ent_hum:sit_med`) + ⅓β(`ent_hum:sit_job`) + o·β(`ent_hum:outcome01`) + t·β(`ent_hum:transp01`) + b·β(`ent_hum:bias01`).

  Eight cells: `pos_transp_unbiased`, `pos_transp_biased`, `pos_opaque_unbiased`, `pos_opaque_biased`, `neg_transp_unbiased`, `neg_transp_biased`, `neg_opaque_unbiased`, `neg_opaque_biased`. The anchor of every cell is the M1 `ent_hum` coefficient, the constant difference the additive model implies. Serial-number AI profiles inform the model but not the contrast, because no human has a serial number.
- **Leg (b), SC3: cell `status_slope_by_agent`.**
  - Agent-specific ranking slopes with 95% intervals: AI `status01`; program `status01 + ent_cp:status01`; human `status01 + ent_hum:status01`.
  - Pooled two-df Wald test of `ent_hum:status01 = ent_cp:status01 = 0` in the agent-specific model: `mice::D1` on the model with and without the two terms.
  - Mean ML AIC over slices for two pairs: M1 against M5, and the agent-specific model without against with the two terms.
- **Reported without label weight.** Human − program contrasts in the same eight cells; the average of the eight human − AI cells; the supported agent-by-framing contrasts (`ent_hum:agent_male`, `ent_cp:agent_male`, `ent_cp:serialnr`) with intervals; M5's agent main effects under 0/1 coding, which explains why Table 3 prints 0.77 (0.22) for the human term where M1 prints 1.17 (0.07).
- **Software.** `lme4`, `lmerTest`, `mice`, `mitml` 0.4-5 (used by `mice::D1`), `car` 3.1-2, `carEx` 0.2-0.
- **Gates.** `G-fit`. Recode gate: M1 refitted on the recoded data reproduces every anchor slope within max(1e-3 · |estimate|, 0.01 · SE). Full rank of the agent-specific model in every slice.
- **Fallbacks.** `F-opt`. `F-wald`: if `mice::D1` returns an error or a non-finite statistic on the completed fits, use `car::linearHypothesis(fit, c("ent_hum:status01 = 0", "ent_cp:status01 = 0"))` on the same fits with `carEx` attached, so that its `linearHypothesis.mira` method is dispatched. This is the pooled Wald machinery of R 155–156; `carEx` itself exports no `linearHypothesis`.
- **Standing.** Leg (a): `equally_defensible`; the additive model is a reasonable summary of the average contrast, and the interacted model is the reasonable one for the scope wording. Leg (b): `correction`; restricted likelihoods are not comparable across fixed-effect specifications (Pinheiro & Bates 2000).
- **Blinding.** `outcome_blind`. **Estimand relation.** Leg (a) `changed_estimand` (contrasts within performance cells); leg (b) `same_estimand`. **Role.** Both separate. Leg (a) is reported beside C1 and never changes its label.
- **Rules.**
  - Leg (a): directional, positive, δ = half the M1 anchor (descriptive), 95% intervals, cell logic `all`. A claim that the contrast is positive in every cell needs each cell at its own 95% level, so no multiplicity adjustment applies to `holds`. Bonferroni intervals over the eight cells are reported beside any cell that does not hold.
  - Leg (b): judgement, locked text: "`does_not_hold` if the pooled two-df Wald test of the two agent-by-status terms in the agent-specific model rejects at the 5% level. Otherwise `indeterminate`: consistency across agents is an absence claim, and no margin for a meaningful slope difference is available. The agent-specific slopes, their differences with 95% intervals and the two ML AIC differences are reported with either label." It is not executable because it rests on a two-parameter test without a margin.

### T1-04. Agent contrast at first exposure

- **Shortlist item:** S4 (memos A, B). **Claim:** C1 (separate). **Choice:** B6.
- **Threat.** Each respondent rates AI, program and human agents on the same tasks, so the human advantage may partly reflect side-by-side comparison. Vignettes come in situation blocks (pp. 1000–1001 [12–13]), so the preceding profile of the same situation can serve as a benchmark. The authors probed only linear order interactions (R 272–306).
- **Anchor.** M1.
- **Before.** All six ratings per respondent.
- **After, cell `first_vignette`.** Rows with `vignette_order == 1`, one per respondent (578 rows). `lm` with the M1 fixed effects without `vignette_order`; no random intercept. Variance: `clubSandwich::vcovCR(type = "CR2", cluster = deck_nr)` with Satterthwaite df, because first-position profiles repeat within decks. Pooled with `pool.scalar` at the mean Satterthwaite df.
- **After, cell `first_in_block`.** Rows at position 1 or whose situation differs from that of the respondent's preceding position. M1 formula and random intercept unchanged, pooled as the anchor.
- **Contrast.** `ent_hum` in both cells.
- **Reported without label weight.** The same `first_vignette` cell with HC2 variance; the program − AI contrast and the AI ranking contrast in both subsets. The ranking contrast is too imprecise at first exposure (about 210 AI rows) to carry a label.
- **Software.** `stats`, `lme4`, `lmerTest`, `mice`, `clubSandwich`, `sandwich` 3.1-1.
- **Gates.** `G-fit` for the mixed model. Rank gate, evaluated on the completed `first_vignette` `lm` fit of every slice: full column rank and no aliased coefficient. Count gate: at least 100 AI and 100 human rows at position 1; otherwise `first_vignette` is infeasible (`insufficient_data`). Block gate for `first_in_block`: each respondent's situations occupy consecutive positions for at least 99% of respondents; otherwise that cell is infeasible (`unavailable_inputs`).
- **Fallbacks.** `F-opt`. `F-controls`, triggered only when a completed `first_vignette` `lm` fit fails the rank gate: refit all ten slices without the seven respondent controls. `lm` completes on a rank-deficient design and marks the aliased coefficients, so the gate is read from the fit and the CR2 variance is computed only once it passes. If the refit still fails the rank gate, the cell is infeasible (`nonidentified`).
- **Standing.** `equally_defensible`: separate evaluation and joint evaluation are both defensible readings of "using AI is judged less acceptable". **Blinding.** `outcome_blind`. **Estimand relation.** `changed_estimand` (first exposures only). **Role.** Separate, reported beside C1.
- **Rule.** Directional, positive, δ = half the M1 anchor (descriptive), 95% intervals, cell logic `all`.

### T1-05. Ordinal model for the bounded rating

- **Shortlist item:** S6, trimmed (memo A; memo B dissents). **Claim:** C2. **Choice:** B7.
- **Threat.** The outcome is one 7-point item with 17.91% of ratings at 1 and 8.68% at 7 (schema). C2 is a small effect (0.20, SE 0.09) among vignettes that sit near the floor.
- **Anchor.** M2.
- **Sample.** AI rows of all ten slices.
- **Before.** Linear mixed model on the 1–7 codes.
- **After.** `ordinal::clmm`, logit link, flexible thresholds, `nAGQ = 10`, `Hess = TRUE`, `control = ordinal::clmm.control(method = "ucminf")`, on `factor(acceptance, levels = 1:7, ordered = TRUE)` with the M2 fixed effects and `(1 | rowid)`. Age and schooling are centred and income is centred and divided by 1,000, a reparameterisation that leaves the ranking coefficient unchanged. The optimiser is `ucminf` because the package default (`nlminb`) stopped above the gradient gate on synthetic data of this size although the fits were well conditioned; the choice of optimiser alters no part of the model.
- **Mapping to the rating scale.** Cell `m2_status_clmm_ame` is the average, over the AI rows of a slice, of the model-implied expected rating at top ranking minus that at bottom ranking, other covariates as observed. The respondent intercept is integrated out with 21-point Gauss–Hermite quadrature (weights must sum to 1 and return unit variance within 1e-8). This is a difference in mean ratings, the estimand of the anchor coefficient.
- **Inference.** Delta method: numerical Jacobian (`numDeriv::jacobian`) of the average difference with respect to all 23 parameters of `vcov(fit)`: six thresholds, 16 slopes and the log of the respondent-intercept SD (`log(as.numeric(fit$ST[[1]]))`). The covariance is `vcov(fit)`. Pooled with `pool.scalar`, n = rows, k = 23.
- **Reported without label weight.** The latent-scale ranking coefficient with its interval; category shares by ranking level.
- **Software.** `ordinal` 2023.12-4.1, `ucminf` 1.2.2, `numDeriv` 2016.8-1.1, `lme4` (for `GHrule`), `mice`.
- **Gates.** In every slice: optimiser convergence (`fit$optRes$convergence` equal to 1, 2 or 4, the codes `ucminf` returns for a normal stop); maximum absolute gradient below 1e-4 and Hessian condition number below 1e6, read from `summary(fit)$info$max.grad` and `$cond.H`, which are formatted strings and are converted with `as.numeric`; strictly increasing thresholds; finite standard errors.
- **Fallbacks.** `F-laplace`: if the gate fails on a completed fit in any slice, refit all ten slices with `nAGQ = 1` and the same `ucminf` control. If it still fails, the cell is infeasible (`failed_diagnostics`).
- **Standing.** `equally_defensible`. Treating a 7-point rating as metric is common in factorial surveys, and a cumulative-link model is a standard alternative for a bounded ordinal item (Liddell & Kruschke 2018). **Blinding.** `outcome_blind`. **Estimand relation.** `same_estimand` through the stated mapping. **Role.** Core for C2.
- **Rule.** Directional, positive, δ = half the M2 anchor (descriptive), 95% interval.
- **Not run for C1.** A contrast of 1.17 with SE 0.07 cannot plausibly change label under a link function.

### T1-06. Vignette contrasts without the row-wise imputed respondent controls

- **Shortlist item:** S7 (memo C; implementation from memo A). **Claims:** C1, C2. **Choice:** B8.
- **Threat.** `mice` runs on the long file with the default predictor matrix (R 35–49), so a respondent's missing income or schooling is imputed separately for each of their six rows. Imputed income differs within 559 of 5,780 respondent–imputation groups and schooling within 17 (schema). Both are respondent-level quantities (codebook p. 2).
- **Anchor.** M1 and M2.
- **Before.** Seven respondent controls, ten imputations.
- **After.** M1 and M2 without `gender_male`, `gender_other`, `education_years`, `age`, `hhincome`, `country_ger` and `country_swiaut`, fitted once on the observed slice after dropping the one row with a missing rating. Everything else is unchanged. Intervals are estimate ± t(0.975, residual df) · SE, the anchor's complete-data df convention.
- **Cells.** `m1_human_no_controls` (C1), `m2_status_no_controls` (C2).
- **Reported without label weight.** The three T1-02 contrasts from the same fits, with 90% and 95% intervals; the count of respondents with within-person variation in an imputed field, per slice.
- **Software.** `lme4`, `lmerTest`, `mice`.
- **Gates.** `G-fit`. Exactly one row dropped (3,467 rows in M1); no missing value in any model variable.
- **Fallbacks.** `F-opt`.
- **Standing.** `correction`. A respondent-level scalar that takes different values across one respondent's rows contradicts its definition. Vignette profiles are assigned by design, so the affected controls are not needed to identify the contrasts, and removing them removes the fault without a new imputation model.
- **Blinding.** `outcome_blind`. **Estimand relation.** `same_estimand`: with randomised profiles the adjusted and unadjusted linear contrasts target the same mean difference. **Role.** Core for C1 and C2.
- **Rule.** Directional, positive, δ = half the rerun anchor (descriptive), 95% intervals.
- **Reading.** `holds` shows that the incoherent imputations are immaterial to the claim. A changed label would show that the claim depends on including those controls.

### T1-07. Excluding speeders and straightliners

- **Shortlist item:** S8 (memo B). **Claims:** C2, C3, C4 (all separate). **Choice:** B9.
- **Threat.** No attention, speeding or straightlining screen is reported. Page time ranges from 2.874 s to 1,321.06 s with skewness 7.06 (schema), against a reported mean of about 80 s (p. 1000 [12]). Careless ratings pull every contrast towards zero, which favours the two absence claims. The authors' check enters raw seconds linearly (R 234–267).
- **Anchor.** M1 and M2.
- **Before.** All 578 respondents.
- **After.** Flagged respondents are dropped with all six rows from every slice; models and pooling are the anchor's.
  - *Speeder.* A row's relative speed is the median `timer_page_submit` over all ratings of the same profile divided by the row's time. A respondent is flagged if the median of their six relative speeds is 2.0 or more (adapted from Leiner 2019; the cutoff is locked).
  - *Straightliner.* The respondent has six observed ratings and all are identical. Both flags are computed once, on the observed slice, so the one respondent with a missing rating is never flagged as a straightliner.
  - Label cells exclude the union of both flags.
- **Cells.** `m2_status_screened` (C2), `m1_cp_vs_ai_screened` (C3), `m2_male_vs_female_screened` and `m2_names_vs_serial_screened` (C4). The C3 and C4 cells report the screened contrast with 90% and 95% intervals and T1-02's two descriptive lines.
- **Reported without label weight.** Each cell under the speeder-only and straightliner-only exclusions; counts flagged by each rule and by deck.
- **Software.** `lme4`, `lmerTest`, `mice`.
- **Gates.** `G-fit`. Timer gate, evaluated on the completed union-exclusion fits: the codebook says "Umfrage refers to the introduction page"; if 90% or more of respondents have an identical time on all six rows, the field is not a per-vignette time and the gate fails. If fewer than six respondents are flagged, the cell is still run and reported as unable to change anything.
- **Fallbacks.** `F-opt`. `F-straightline`, triggered only when the completed union-exclusion fits fail the timer gate: the label cells use the straightliner exclusion alone. The speeder flag is computable for every row (no time is missing or zero; schema), so the union fits can always be completed; were that not so, the label cells would be infeasible (`unavailable_inputs`).
- **Standing.** `equally_defensible`. **Blinding.** `outcome_blind`. **Estimand relation.** `changed_estimand`: the exclusion conditions on behaviour recorded after exposure, so it is never a correction. **Role.** Separate; labels are reported beside the claims.
- **Rules.** C2: directional, positive, δ = half the M2 anchor (descriptive), 95% interval. C3 and C4: judgement, locked text for each cell: "`does_not_hold` if the pooled 95% interval of the screened contrast excludes zero. Otherwise `indeterminate`: the claim asserts the absence of an effect, and no fixed margin for a meaningful difference is available, so an interval that includes zero cannot support `holds`. The estimate, its 90% and 95% intervals, the two descriptive benchmark lines and the counts of excluded respondents are reported with either label." C4 cell logic `all`. The rule is not executable for the reason given in T1-02.

### T1-08. Ordering of status and performance effects

- **Shortlist item:** S9 (memo C). **Claims:** SC4, SC5, SC6. **Choice:** B10.
- **Threat.** The paper reads relative importance from the ordering of point estimates: "it is more important who does the task than how they do the task" (p. 1006 [18]). The human advantage exceeds the outcome penalty by 0.07 points (1.17 against 1.10). The script tests other coefficient differences but not these (R 145–168).
- **Anchor.** M1 and M2 unchanged. The anchor of each cell is the gap computed from the anchor fit, which is how the paper makes the comparison.
- **Before.** Point estimates compared by eye.
- **After.** Each gap is a signed linear contrast with its pooled interval from the full covariance. With H = β(`ent_hum`), R = β(`status_high`), O = −β(`outcome_neg`), B = −β(`bias_yes`) and T = β(`transp_yes`):
  - SC4 (M1): `human_minus_outcome` (H − O), `human_minus_bias` (H − B), `human_minus_twice_transparency` (H − 2T).
  - SC5 (M2): `outcome_minus_rank_ai` (O − R), `bias_minus_rank_ai` (B − R), `transparency_minus_rank_ai` (T − R).
  - SC6 (M1): `performance_sum_minus_status_sum` ((O + B + T) − (H + R)).
- **Reported without label weight.** Each component with its sign; both SC6 sums with intervals; Bonferroni intervals within each claim.
- **Software.** `lme4`, `lmerTest`, `mice`.
- **Gates.** `G-fit`; positive pooled variance for every gap; every component has its claimed sign in the pooled anchor, otherwise the affected cells are infeasible (`nonidentified`).
- **Fallbacks.** `F-opt`.
- **Standing.** `equally_defensible`. **Blinding.** `outcome_blind`. **Estimand relation.** `diagnostic`. **Role.** Separate; secondary claims carry no focal verdict weight.
- **Rule.** Directional, positive, 95% intervals, cell logic `all`. Because anchor and alternative share the point estimate, the rule reduces to: `holds` if the lower bound is above zero, otherwise `weakened_uncertain` (the ordering is not established). `does_not_hold` cannot occur. If a rerun gap is itself not in the claimed direction, the rule returns `indeterminate`; the printed ordering then fails to reproduce, which is reported under reproduction.
- **Scope.** The gaps compare these particular vignette changes (for example, recovery against death). They do not rank the general importance of the constructs.

### Shared assumptions

- T1-02 to T1-08 keep the respondent-only variance that T1-01 challenges; their intervals are conditional on it. The one exception is T1-04's `first_vignette` cell, which uses a deck-clustered variance. T1-02 reports the crossed-model sensitivity for the absence claims.
- T1-01 keeps the additive mean structure that T1-03 relaxes.
- Every check except T1-06 keeps the deposited imputations. T1-06 reports the T1-02 contrasts without them.
- T1-07's C3 and C4 legs and the sensitivity lines use T1-02's rule and descriptive benchmarks and inherit its reading.

## (c) How labels aggregate

Cell labels follow `rubrics/verdict_calibration.md`. A leg takes the weakest cell label its cell logic needs. Only core legs count towards a claim, in this order:

1. No core leg, or all infeasible → `Untested`.
2. A correction `does_not_hold` → `Not supported`.
3. An equally defensible leg `does_not_hold` → `Fragile`.
4. A correction `indeterminate`, or every core leg → `Indeterminate`.
5. Any core leg other than `holds`, or any unresolved threat → `Qualified`.
6. Otherwise → `Robust`.

| Claim | Corrections | Equally defensible |
|---|---|---|
| C1 | T1-06 | T1-01 |
| C2 | T1-06 | T1-01, T1-05 (different assumptions) |
| C3 | — | — |
| C4 | — | — |

C3 and C4 have no core leg and read `Untested` under step 1, with the reason given in section (a). C1 and C2 each have an unresolved threat, so neither can read `Robust`. Separate legs (T1-02, T1-03, T1-04, T1-07, T1-08) are reported with their own labels and never change a focal label.

## (d) Contested choices

| ID | Original choice | Alternative | Claims | Provisional position | Would change if |
|---|---|---|---|---|---|
| B1 | Respondent intercept only; ratings of one profile treated as independent given the respondent | Crossed profile and deck intercepts, or deck-clustered variance | C1, C2, C3, C4 | Equally defensible | An authoritative source on factorial surveys with deck-shared profiles required a profile-level term (→ Inferior), or the claims were restricted to these 132 texts (→ Original preferred) |
| B2 | Absence inferred from p > 0.05 and a power statement | Contrast-level intervals without an absence verdict; an equivalence test where a fixed margin exists | C3, C4 | Error | The paper were shown to report an equivalence bound or test for these contrasts |
| B3 | H3 tested as serial number against the female name | Serial number against the pooled names | C4 | Inferior | H3 were shown to concern the female name specifically |
| B4 | Model comparison by AIC from REML fits with different fixed effects | ML refits | SC3 | Error | The script were shown to have used ML for the reported AICs |
| B5 | Additive pooled model used to support "irrespective of performance" | Agent-specific slopes and contrasts within performance cells | C1, SC4 | Inferior | The claim were limited to the average contrast |
| B6 | Joint within-respondent evaluation with a linear order control | First-exposure contrast | C1 | Equally defensible | The paper's claim were explicitly about isolated judgments (→ Inferior) |
| B7 | Linear model for a bounded 7-point item | Cumulative-link mixed model | C2 | Equally defensible | The claim concerned a latent scale or a slope comparison across groups at different distances from the floor (→ Inferior) |
| B8 | Row-wise imputation of respondent-level variables | One draw per respondent, or no imputed controls | C1, C2, C3, C4 | Error | Income and schooling were shown to have been asked once per vignette |
| B9 | No response-quality screen | Excluding speeders and straightliners | C2, C3, C4 | Equally defensible | A screen had been preregistered or the instrument had contained attention checks |
| B10 | Relative importance read from the ordering of point estimates | Contrasts with joint uncertainty | SC4, SC5, SC6 | Inferior | The ordering statements were explicitly descriptive of this sample only |

Positions rest on method and design and do not move with an estimate.

Two decisions of this plan are themselves contested:

- **Leaving C3 and C4 untested.** The paper's f² = 0.02 is the only effect size it states, and its own power figures show that it refers to a whole-model test (T1-02). No margin for one contrast is therefore stated in the paper, and none is cited from outside it. The position would change before the lock if a field-specific smallest effect of interest for single-item moral-acceptability ratings were cited, or if the authors documented a per-contrast target; T1-02 would then become an equivalence test against that fixed margin and a core leg for C3 and C4.
- **The standing of T1-01.** See B1.

## (e) Considered and not run; external candidates

### Considered and not run

| Proposal | Outcome | Reason |
|---|---|---|
| S5: Mundlak within–between model as a core leg (memo A) | Not run | All respondents in a deck rate the same six profiles (schema), so respondent means of the predictors are deck constants and the within slope is a deck-fixed-effects estimate. For C2, with about two AI profiles per deck, the loss of precision is fixed by the design and would not show fragility; the between part rests on 22 deck means. Respondents are randomised to decks, so between-deck variation is experimental, not confounded. |
| S7 as a respondent-level re-imputation (memo C) | Replaced by T1-06 | A new imputation model adds analyst choices (predictors, donor pool, matching) exceeding the fault it repairs. Removing the affected controls tests the same consequence with none. |
| S3 leg (c): human − AI on common support as a core correction (memo A) | Reported inside T1-03 | A shift in a contrast of 1.17 with SE 0.07 cannot plausibly change C1's label, and "inferior" standing for the additive average is not defensible in a near-orthogonal design. |
| S6 for C1; probit duplicate; latent standardised effects; latent-scale agent-by-bias term (memo A) | Not run | C1 cannot plausibly change under a link function. The other items repeat the test on another scale, or interpret a mechanism no claim rests on. |
| f² = 0.02 as the verdict-bearing margin, read as the partial f² of one contrast (memo B) | Not used | The paper's power figures match a joint test of all slopes and not a test of one contrast (T1-02), so the paper states no margin for a single contrast. |
| 0.10 SD as the verdict-bearing margin (memo A) | Descriptive line in T1-02 | Its justification for this construct is the paper's own status estimate from the same sample; the rubric treats that as a benchmark, not a fixed margin. |
| Bayes factors for the absence claims (memo A) | Cut in the shortlist | The prior scale is no better justified than the margin. |
| Four-contrast conjunction for C4 (memo B) | Two construct contrasts form the leg; the printed pair is reported | The printed contrasts are linear combinations of the same two parameters and restate the conjunction with noisier pairs. |
| Deck-clustered CR2 as the only or a co-equal label cell (memos C, A) | Reported inside T1-01 | With 22 clusters the interval widens through the small-cluster df alone, even without dependence, so it cannot distinguish dependence from a df penalty. |
| Leave-one-deck-out leverage on C2 (memo C) | Cut in the shortlist | No non-arbitrary threshold; the "all 22 hold" rule restates that C2 is borderline. |
| Lagged-attribute carryover model (memo A) | Cut in the shortlist | Many terms without a decision rule; T1-04's subsets answer the question directly. |
| Label for C2 at first exposure | Reported inside T1-04 | About 210 AI rows; imprecision is foreseeable and uninformative. |
| Holm adjustment across H1–H5 | Not run | H5 has one designated coefficient; the adjustment moves a threshold, not an estimate. |
| Respondent random slopes | Not run | Negligible variance contribution with 578 respondents; covered by the deck-clustered variance reported in T1-01. |
| Moderation of the AI ranking effect by situation or performance | Not run | A moderation test of an effect with t ≈ 2.2 has little power and no memo supplies a rule. |
| Rerunning `mice` from seed 20 as the data route (memo B) | Deposited imputations used | The deposit holds the published draws fixed and removes a dependence on random-number reproduction. |
| Splitting C1 into an average claim and a scope claim | Not split | All three memos treat the scope wording as a separate leg; Step 1 defines C1 by the M1 coefficient. |

### External candidates

All ten are `outcome-blind`. None is adopted as a check.

| ID | Answer | Reason |
|---|---|---|
| X-01 | Limit the data cannot test | Perceived gender and human-likeness of the three labels were not measured and the German texts are not released. Recorded by the memos; in C4's unresolved threats. |
| X-02 | Testable part already covered by memo C (T1-08); remainder a limit | T1-08 tests the orderings with joint uncertainty. That the ordering depends on the range of each manipulation cannot be tested; it is T1-08's scope note. |
| X-03 | Limit the data cannot test | No measure of downstream standards, resources or organisation-wide effects exists. Carried as a scope limit. |
| X-04 | Already covered by memos A and B (T1-04) | R 272–306 confirms that only linear position terms were tested. T1-04 runs the first-vignette and first-in-block contrasts the candidate suggests. |
| X-05 | Limit the data cannot test | No measure of perceived category or status value exists. T1-02 reports the rating difference only; the limit is in C3's unresolved threats. |
| X-06 | Limit the data cannot test | The fielded item wording for the other agents and situations is not released, and one item cannot separate a judgement of the deployment from the agent's moral standing. Carried as a scope limit. |
| X-07 | Cut as a check | R 191–196 confirms that only status-by-agent terms were fitted. The framing-consistency sentence is not a documented secondary claim and is an absence claim without a margin, and C4's label does not depend on it. The three supported agent-by-framing contrasts are reported inside T1-03. |
| X-08 | Already covered by a memo (memo C; T1-02) | Memo C holds that the power value is no threshold for one contrast, and T1-02 reports the contrast-level intervals the candidate asks for. The candidate's omnibus power figures (0.796, 0.850 and 0.770 for 15, 11 and 17 slopes) were recomputed from the paper's stated inputs and confirmed. They are evidence that f² = 0.02 is a whole-model quantity and one reason C3 and C4 carry no equivalence verdict. The release contains no script for the power statement, so the authors' exact calculation remains unrecovered. |
| X-09 | Limit the data cannot test | Supervised or advisory AI and other settings were not fielded. Recorded by the memos; the supervision confound is in C1's unresolved threats. |
| X-10 | Already recorded by memo C; not promoted in the shortlist | No focal claim rests on the bias coefficient. That "bias" is operationalised differently by situation is a scope note for T1-03 leg (a) and T1-08. |

## (f) Dissent

| Point | Resolution |
|---|---|
| Memos A and B class the dependence check as a `correction`. | Locked as `equally_defensible`: with individual randomisation to decks, inference conditional on the fixed profiles is legitimate, so the argument for a correction is incomplete. Memo B named this fallback. |
| Memo C would use the deck-clustered CR2 variance alone on unchanged point fits. Memo A would take the weaker of the two cells. | The crossed model carries the label; CR2 is reported. The crossed model estimates the dependence, whereas CR2 with 22 clusters widens intervals regardless. If the two disagree on whether the lower bound is above zero, both are reported and the label is unchanged. |
| Memo B would test C3 and C4 against f² = 0.02, read as the partial f² of one contrast. | Not used. The paper's power figures show a whole-model test, so the paper states no margin for one contrast; memo C's position is adopted and both claims read `Untested`. |
| Memo A would lock 0.10 SD (about 0.19 points). | Reported as a descriptive line. Its construct-specific justification is a same-sample estimate. |
| Memo B holds that the ordinal model changes efficiency and scale, not validity, and would not run it. | Run for C2 only, as `equally_defensible`. The rubric counts a large floor share as a vulnerable assumption, and the mapping keeps the mean-difference estimand. Memo B's argument is why it is not a correction and not run for C1. |
| Memo C wants a coherent re-imputation as the correction; memo B calls dropping controls uninformative in a randomised design. | T1-06 drops the controls because the schema proves a defect in exactly those variables, which is a specific reason. A changed label would open a re-imputation in Tier 2. |
| Memo A proposed the within-respondent model as a core leg. | Not run; see section (e). |
| Memo C allows no statistical fallback. | One optimiser change (`F-opt`) is locked, because it alters no part of the statistical specification. |
| Memo C would judge the ordering gaps with simultaneous intervals over all seven gaps. | Each claim is a conjunction, which needs each gap at its own 95% level. Bonferroni intervals within each claim are reported. |
| Memo C would report the scope contrasts for all outcome × transparency × bias cells from a cell-means model; memo B would label the least favourable cell only. | All eight cells are labelled, from the two-way agent-specific model. A cell-means factor leaves about five profiles per cell and keeps the situation effects common, although they reverse sign between agents. |
