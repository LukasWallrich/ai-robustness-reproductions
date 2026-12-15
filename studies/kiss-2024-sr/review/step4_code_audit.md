# Step 4B Code, Result, and Concordance Audit: kiss-2024-sr

## Defects

None.

## 1. Compliance with the locked plan (`protocol/tier1_plan.md` & `protocol/checks.json`)

Every saved Tier 1 result (`results/tier1/T1-01.json` through `T1-09.json`) reports `execution_status: "complete"`, carries the exact SHA-256 digest of the locked `protocol/checks.json` (`42dde770f617ef3f7ed5839e5dbd87bd5a10967a29d7199d17445181f75c7b5`, matching `protocol/lock_receipt.json`), and passes `verdict_engine.py check-results --study .`. A scan of all JSON files in `results/tier1/` and `results/tier2/` confirmed zero computed floating-point numbers embedded inside string fields.

| Audit dimension | Locked specification | Verified execution |
|---|---|---|
| Samples & structural gates | `raw data` sheet of both workbooks; 106/77 participants; 36,040/26,180 rows; 6,360/4,620 probes; 3 no-go & 6 co-located probes per block; RT in seconds × 1,000, unconditional counts `<100` / `>5000` ms = 167/101 (Exp 1) and 64/13 (Exp 2); anchor RT = go trials in `[100, 5000]` ms (32,600 / 23,797 rows) | Enforced via `stopifnot()` in `analysis/03_tier1/common.R` (`read_exp()`). Mediation subsets verified as 5,064 / 2,842 / 5,724 (Exp 1) and 3,475 / 2,036 / 4,184 (Exp 2); lagged within-block probe pairs verified as 5,300 (Exp 1) and 3,850 (Exp 2). |
| Signs, orientation & reference levels | Claimed direction positive on export with unoriented values saved under `raw`. Mixed models: `absent` (1 = absent, 0 = music) positive for `mw`/`rt`, negated for `tf`/`ed`/`mood`/`arousal`; `qualifier` uses TF (code 2) as reference, contrasting ED (code 3) negated so lower alertness in ED is positive. Path models: `X = 1` (music), `Y = 1` (TF or ED vs MW = 0), product negated for `rt`. `T1-06` `speed = 1000/RT` negated before monotone ms transform. `T1-07`/`T1-08` participant differences oriented to claimed direction (`-mm_sign(y)` for `music - absent`). | Verified line-by-line in `mm.R`, `path_models.R`, `bootstrap.R`, `order.R`, and `separate.R`, and numerically confirmed across 18 independent reruns. |
| Contrasts, defaults & nuisance terms | Anchor mixed models omit time-on-task (locked Decisions to review 3): `lme4::glmer(..., family = binomial("logit"), nAGQ = 1)` with Wald `± 1.96 SE` for binary states; `lmerTest::lmer(..., REML = TRUE)` with Satterthwaite 95% `t` CI for Gaussian outcomes. `T1-01` changes `(1 | ID)` to `(1 + absent | ID)` keeping `+ (1 | order)`. `T1-02` adds `period_c` (`-0.5` first half, `+0.5` second half). `T1-04` splits `X`, `mood`, `arousal` into participant means (`_B`) and deviations (`_W`) on the estimation rows, dropping only intercept-aliased `_B` terms (0 dropped across all full fits and draws). `T1-09` codes observed rating levels as parallel mediators with reference-level invariance (`a_k` sum to 0) and merges sparse levels (`<50` rows or `<10` in either binary outcome class) towards midpoint 3 (`e2_arousal_mwed` merged level 5 into 4; raw counts verified: 14 MW, 6 ED, 20 total). | Exact match throughout. |
| Seeds & RNG | `Mersenne-Twister`, `Inversion`, `Rejection`; serial pre-generation of index matrices before parallel dispatch. Seeds: `20260601`/`20260602` (participants), `20260611–13`/`20260621–23` (rows), `seed + 100` for 15,000-draw Monte Carlo extensions. | Exact match in `path_models.R` (`draws()`) and `bootstrap.R` (`streams()`). Precision gate verified: only `T1-09` Exp 2 triggered extension (`e2_arousal_rt` 5,000-draw lower CI `0.0878 <= 2 × 0.1285`), extending Exp 2 in `T1-09` to 20,000 draws (`20260702` + `20260721–23`). Extending `row` and `pool` alongside `category` in Exp 2 of `T1-09` preserves paired `benchmark_difference_ci` and matches the plan's "all cells of that experiment in that check are recomputed on 20,000 draws" (while retaining the 5,000-draw `t1_03` comparator alongside `participant_pooled`; keeping 5,000-draw anchors in `T1-09` Exp 2 changes zero cell labels). |
| Gates, fallbacks & status fields | G-MM 3-optimizer ladder (`bobyqa` maxfun 2e5, `nloptwrap`, `Nelder_Mead` maxfun 5e5); singular fits pass and report variance components. `T1-01` fallback `F1` (`(1 | ID) + (0 + absent_c | ID) + (1 | order)`) triggers only if primary fails all 3 optimizers. G-PATH requires full-sample validity and `<= 1%` invalid bootstrap draws (never redrawn). | All mixed models in `T1-01`, `T1-02`, and `T1-06` passed G-MM on `bobyqa` (`route: "primary"`, `F1` not triggered). Singular fits occurred only on the 2-level `(1 | order)` intercept (`e2_mw`, `e1_ed`, `e1_mood`, `e1_arousal`, and anchor `e2_rt`), with full `VarCorr` tables logged. Every path model in `T1-03`, `T1-04`, `T1-05`, and `T1-09` had `0` invalid bootstrap draws (`evidence_status: "eligible"` on every cell). |

## 2. Independent clean-room `methods_recode` audit & restricted-data check

- **Anchor mode and non-tuning (`anchor_mode: "methods_recode"`, `original_lang: "none"`).** No original analysis code was released (`dossier/code_static/SCREENING.md`). Both `analysis/01_anchor/anchor.R` (`PATCHES.md`) and `analysis/02_recode/recode.R` (`RECODE_NOTES.md`) faithfully implement independent clean-room readings of the paper's Methods and open workbooks without tuning to printed values:
  - Both retained the go-only RT exclusion rule (`333` exclusions vs printed `1,084`) and the negative `e1_med_arousal_rt` product (`-5.297` vs printed `+0.153`), rather than searching for post-hoc masks or sign flips.
  - Both independently included `time_on_task` per pp. 3 and 8 of the paper (isolated from the locked no-time Tier 1 anchor in `T2-01`).
  - `analysis/01_anchor/anchor.R` literally followed the "linear mixed model" prose using Gaussian REML (`lmerTest::lmer`) for binary states, whereas `analysis/02_recode/recode.R` followed the "binary dependent variable" / "reference category" prose using logit `MASS::glmmPQL` (and passed the Step 3B deny-list audit in `provenance/log.jsonl`).
- **Attribution of `anchor_vs_recode` divergences.** In `results/concordance.json`, `anchor_vs_recode` achieves **100/130 Exact** and **30/130 Not reproducible** (`0` Minor, `0` Material). All 30 non-exact comparisons are the 6 binary thought-probe models (5 statistics each), where `anchor.R` (`method: "optimizer"`, Gaussian LMM) and `recode.R` (`method: "iterative"`, logit `MASS::glmmPQL`) use different estimation families and method identifiers. Every one is transparently attributed in `analysis/04_tier2/concordance_causes.yaml` and confirmed by controlled single-change refits in `results/tier2/T2-01.json` (which reproduce `repro_anchor.json` to `< 1.1e-12` and `repro_recode.json` to `< 1.6e-8` on the exact same observations and timed design).
- **Restricted data check.** Confirmed from `intake/rights.md`, `dossier/schema_summary.md`, `results/repro_anchor.json`, and `results/repro_recode.json` that **0 of 130 targets** depend on restricted or exempted datasets (`reproduction_scope: "full"`, `unavailable_source_records: []`). All four focal claims have `availability: "open"`.

## 3. Independent rerun verification

An independent R script (written from scratch without sourcing any file under `analysis/`, run via the study's pinned `env/renv/library` with `OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1`) reloaded both raw Excel workbooks and recomputed core and diagnostic comparisons across all four focal claims:

| Claim | Check & cell | Independent rerun (`estimate`, `[lo, hi]`) | Max abs. diff vs saved JSON |
|---|---|---|---|
| Data | Raw rows / go RT exclusions | Exp 1: 36,040 / 260 go (268 all); Exp 2: 26,180 / 73 go (77 all) | `0` (exact) |
| C1 | `T1-01` `e1_tf` (random slope) | `0.283598`, `[-0.070095, 0.637291]` | `3.89e-16` |
| C1 | `T1-01` `e2_mw` (random slope) | `0.859703`, `[0.428702, 1.290704]` | `2.89e-15` |
| C1 | `T1-02` `e1_mw` (period) | `0.399695`, `[0.274310, 0.525079]` | `5.00e-16` |
| C2 | `T1-01` `e1_rt` (random slope) | `7.344410`, `[-23.037618, 37.726439]` | `4.26e-14` |
| C2 | `T1-01` `e1_ed` (random slope) | `0.348339`, `[-0.000198, 0.696876]` | `1.11e-16` |
| C2 | `T1-01` `e2_ed` (random slope) | `0.134529`, `[-0.332832, 0.601890]` | `4.44e-16` |
| C2 | `T1-06` `e1_rt_speed` (1000/RT -> ms) | `0.644307`, `[-2.110298, 3.366082]` | `4.89e-15` |
| C2 | `T1-06` `e1_rt_cap5000` (capped) | `13.640730`, `[6.110355, 21.171106]` | `4.26e-14` |
| C3 | `T1-01` `e1_mood` (random slope) | `0.476101`, `[0.332178, 0.620023]` | `3.89e-16` |
| C3 | `T1-03` `e1_mood_mwed` (5k part. boot) | `0.063498`, `[-0.057039, 0.198866]` | `5.55e-17` |
| C3 | `T1-04` `e1_mood_mwed` + `bench_diff_ci` | `0.017170`, `[-0.091034, 0.112816]`; `[-0.113625, 0.066212]` | `2.64e-16` / `1.39e-16` |
| C3 | `T1-09` `e2_arousal_mwed` (merge 5->4 pt) | `0.188951` | `2.22e-16` |
| C3 | `T1-09` `e2_arousal_rt` (5k trigger + 20k) | 5k `lo=0.087754 <= 2×0.128488`; 20k `7.104128`, `[0.316641, 15.960532]` | `1.24e-14` |
| C4 | `T1-03` `e1_ser_ma_mwed` (5k part. boot) | `0.040511`, `[-0.038948, 0.133198]` | `4.16e-16` |
| C4 | `T1-04` `e1_ser_ma_mwed` (5k part. boot) | `0.064048`, `[0.027707, 0.109080]` | `1.39e-16` |
| Diag | `T1-07` `e1_ed_le1`, `T1-08` `e2_p1_tf`, `T2-02` `e1` | Exact match on Bonferroni CI, Welch CI, and RT decomposition | `<= 4.62e-14` |

## 4. Hand recomputation of every check, leg, and claim label

All directional rules use `direction: "positive"` and `δ = 0.5 × b₀` (with `benchmark_difference_ci` on `T1-04` and `T1-09`). Every leg uses `cell_logic: "all"` (weakest cell drives the leg).

| Leg | Role (Standing) | Rule | Hand cell breakdown | Hand leg label |
|---|---|---|---|---|
| `T1-01-C1` | core (correction) | directional | 3 `holds` (`e1_mw`, `e2_mw`, `e2_tf`); 1 `indeterminate` (`e1_tf`: `[-0.0701, 0.6373]`, width `3.10× w₀`) | `indeterminate` |
| `T1-01-C2` | core (correction) | directional | 4 `indeterminate`: `e1_rt` (`[-23.04, 37.73]`, `4.93×`), `e2_rt` (`[-15.68, 30.67]`, `3.76×`), `e1_ed` (`[-0.0002, 0.6969]`, `2.32×`; `p = 0.05013`, negative under both `1.96` and `qnorm(0.975)`), `e2_ed` (`[-0.3328, 0.6019]`, `2.91×`) | `indeterminate` |
| `T1-01-C3` | core (correction) | directional | 4 `holds` (`e1_mood`, `e1_arousal`, `e2_mood`, `e2_arousal`; all `lo > 0`, `b₁ = b₀ >= δ`) | `holds` |
| `T1-02-C1` | core (equally_defensible) | directional | 4 `holds` | `holds` |
| `T1-02-C2` | core (equally_defensible) | directional | 4 `holds` | `holds` |
| `T1-02-C3` | core (equally_defensible) | directional | 4 `holds` | `holds` |
| `T1-03-C3` | core (correction) | directional | 8 `holds`; 4 `indeterminate` (`e1_mood_mwed` `2.78×`, `e1_arousal_mwed` `2.71×`, `e1_mood_rt` `2.99×`, `e2_mood_mwed` `2.65×`) | `indeterminate` |
| `T1-03-C4` | core (correction) | directional | 5 `holds`; 1 `indeterminate` (`e1_ser_ma_mwed`: `[-0.0389, 0.1332]`, `2.95×`) | `indeterminate` |
| `T1-04-C3` | core (equally_defensible) | directional | 11 `holds`; 1 `indeterminate` (`e1_mood_mwed`: `[-0.0910, 0.1128]`, `jhi = 0.0662 > 0`, `2.21×`) | `indeterminate` |
| `T1-04-C4` | core (equally_defensible) | directional | 6 `holds` | `holds` |
| `T1-09-C3` | core (equally_defensible) | directional | 7 `holds` (`e1_mood_mwtf`, `e1_arousal_mwtf`, `e2_mood_mwtf`, `e2_arousal_mwtf`, `e2_arousal_mwed`, `e2_mood_rt`, `e2_arousal_rt`); 5 `indeterminate` (`e1_mood_mwed`, `e1_arousal_mwed`, `e1_mood_rt`, `e1_arousal_rt`, `e2_mood_mwed`, all `jhi > 0`, widths `2.77×–4.88×`) | `indeterminate` |
| `T1-05-C4` | separate (equally_defensible) | judgement | 7 `holds` (5/6 order contrasts + both `crosslag`); 1 `indeterminate` (`e1_order_mwed`: `[-0.0526, 0.1447]`) | `indeterminate` |
| `T1-05-C3` | separate (equally_defensible) | judgement | 3 `holds` (`e2_lag_mood_mwtf`, `e2_lag_mood_rt`, `e2_lag_arousal_rt`); 9 `indeterminate` (reverse lag excludes zero on `e1_lag_arousal_mwtf` and `e2_lag_arousal_mwtf`) | `indeterminate` |
| `T1-06-C2` | separate (equally_defensible) | directional | 8 `holds` (Exp 1 `cap5000`, `allresp`; all 6 Exp 2); 3 `weakened_uncertain` (Exp 1 `cut3000`, `cut2000`, `log`); 1 `does_not_hold` (`e1_rt_speed`: `0.64 ms`, `[-2.11, 3.37]`, `hi = 3.37 < δ = 3.79`) | `does_not_hold` |
| `T1-07-C2` | separate (equally_defensible) | judgement | 8 `indeterminate` (all 99.5% Bonferroni CIs and both `k = 5` totals include zero) | `indeterminate` |
| `T1-08-C1` | separate (equally_defensible) | judgement | 4 `indeterminate` (`e1_p1_tf` and `e2_p1_tf` negative; `e2_p1_tf` CI excludes crossover) | `indeterminate` |
| `T1-08-C2` | separate (equally_defensible) | judgement | 1 `holds` (`e2_p1_ed`, CI above crossover); 3 `indeterminate` (`e2_p1_rt` negative) | `indeterminate` |
| `T1-08-C3` | separate (equally_defensible) | judgement | 1 `holds` (`e1_p1_mood`); 3 `indeterminate` (`e2_p1_arousal` negative) | `indeterminate` |

**Claim aggregation (core legs only; first match applies):**
- **C1 → `Indeterminate`** (`T1-01-C1` correction is `indeterminate`; `T1-02-C1` holds; 2 unresolved threats).
- **C2 → `Indeterminate`** (`T1-01-C2` correction is `indeterminate`; `T1-02-C2` holds; 4 unresolved threats).
- **C3 → `Indeterminate`** (`T1-03-C3` correction is `indeterminate`; `T1-01-C3` and `T1-02-C3` hold; `T1-04-C3` and `T1-09-C3` are `indeterminate`; 4 unresolved threats).
- **C4 → `Indeterminate`** (`T1-03-C4` correction is `indeterminate`; `T1-04-C4` holds; 4 unresolved threats).

## 5. Figures, tickets, `PX-` routing, causes, performance equivalence, cross-checks, and retained assumptions

- **Figures (`manuscript/figures/music-effects.png`, `indirect-effects.png`).** Both images were visually inspected and `analysis/05_figures/figures.R` was checked against the saved JSONs. Every point, interval, panel label, unit, and legend matches `T1-01.json`, `T1-03.json`, `T1-04.json`, and `T1-09.json` with shared scales across experiments (`music-effects.png`) and across mediators within each outcome (`indirect-effects.png`), and no clipped bars or overlapping labels.
- **Tickets & `PX-` handling.** `protocol/postlock_external_candidates.md` (`PX-01`, `PX-02`, `PX-03`) was committed pre-lock (`09:27:48Z`), excluded from `protocol/checks.json` and `protocol/tier1_plan.md` (0 references), and locked at `09:54:23Z`. `protocol/tier2_tickets.md` was committed at `10:10:10Z`—after Step 3 (`10:08:39Z`) and before Step 4A results (`10:33:36Z`)—registering `T2-01` and `T2-02` (from `PX-03`) strictly as retrospective Tier 2 diagnostics, and documenting why `PX-01` and `PX-02` were already covered by locked Tier 1 checks (`T1-02`/`T1-08` and `T1-03`/`T1-05`) without promoting any `PX-` item to Tier 1.
- **Concordance causes (`analysis/04_tier2/concordance_causes.yaml`).** `unattributed` is empty (`0`). Every cited evidence path exists. Only the 30 `anchor_vs_recode` binary comparisons carry a confirmed cause (backed by the controlled single-change refit in `results/tier2/T2-01.json`); all `paper_vs_anchor` and `paper_vs_recode` discrepancies are properly marked `unresolved:`.
- **Performance equivalence (`analysis/03_tier1/PERFORMANCE.md`).** Synthetic pilots (`mm`, `paths`, `units`, `decomposition`) verified exact `identical()` equality between serial and 4-worker parallel code with pre-generated serial RNG streams. The singular-fit message regex fix (`boundary (singular) fit`) was applied after discarding an interrupted partial run and restarting cleanly from scratch in a fresh directory; no locked setting changed and no statistical fallback was triggered by interruption. `analysis/run.sh` unsets `TIER1_CACHE` and passes `--force` to `recode.R` in a temporary directory for clean replay.
- **Cross-checks and shared weaknesses.**
  - `T1-01` leave-one-participant-out jackknife avoids parametric random-slope covariance assumptions and Laplace approximation of slopes, but shares the anchor's omission of `period_c`, conditional log-odds scale for binary states, and unreconstructed go-RT mask. It largely corroborates `T1-01` (including `e1_tf`, `e2_ed`, `e1_rt`, `e2_rt`), diverges slightly on `e1_ed` (jackknife CI `[0.057, 0.824]` vs random-slope `[-0.0002, 0.697]`), and exposes extreme single-participant leverage on `e1_rt` (deleting one participant reverses the estimate from `+7.57` to `-3.71 ms`).
  - `T1-03` leave-one-participant-out jackknife avoids bootstrap resampling discreteness, but shares pooled single-level equations, outcome-selected subsets, linear rating scoring, and concurrent measurement, and assumes symmetric normal sampling (causing `e1_arousal_rt` jackknife CI `[-0.76, 11.36]` to cross zero where the right-skewed participant-bootstrap CI `[0.53, 12.53]` stays positive).
  - `T1-05` within-person order contrast shares concurrent measurement and outcome-selected subsets (all 6 contrasts exclude zero within-person vs 5 of 6 pooled).
- **Assumptions retained inside each reference model.**
  - `T1-01` (random slopes): retains omitted `period_c` (checked jointly in `T1-02`'s non-voting `slope_and_period`, which closely agrees), conditional log-odds non-collapsibility, no differential carryover/withdrawal, unverified at-home playback compliance, ambiguous ED probe wording, and unreconstructed go-RT exclusions.
  - `T1-02` (period): retains participant-intercept-only dependence (invalidating SEs where slopes vary), no differential carryover/treatment×period interaction, compliance/expectancy, and unreconstructed RT sample.
  - `T1-03` (participant bootstrap): retains pooled within/between-person path coefficients (`T1-04`), linear 1–5 rating scoring (`T1-09`), post-treatment outcome-selected row subsets, concurrent self-report measurement, and omitted period/carryover terms.
  - `T1-04` (within-person paths): retains observed participant-mean reliability in small subsets (especially `mwed`, where 2–3 participants have 0 rows and 7–12 lack within-person variation), pooled-logit approximation for binary within-person paths, linear rating scoring, outcome selection, and concurrent measurement.
  - `T1-05` (order & lags): Family (a) retains concurrent measurement and outcome selection; Families (b)–(c) assume a ~50 s lag captures the mechanism, ignore cross-block dynamics, and inherit slight downward Nickell bias on within-person autoregressive terms.
  - `T1-06` (RT variants): retains participant-intercept-only structure (`T1-01`), omitted period (`T1-02`), 100 ms lower floor (`X-05`), and missing event logs for blank/excluded RTs.
  - `T1-07` (low-arousal ED): retains single-item exploratory alertness measure, ambiguous ED probe wording, and no identification of which individuals shifted states.
  - `T1-08` (first-period contrast): low between-participant power (expected in advance), unverified sequence randomization mechanism, and shared office-noise calibration in Exp 2.
  - `T1-09` (categorical ratings): retains pooled within/between-person slopes, outcome-selected subsets, concurrent measurement, and single-mediator (non-serial) structure.

AUDIT: PASS
