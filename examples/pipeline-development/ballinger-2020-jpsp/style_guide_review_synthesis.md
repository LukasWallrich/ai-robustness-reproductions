# Three-Way Post-Release Review Synthesis & Style-Guide Sharpening Plan

**Target reviewed:** `studies/ballinger-2020-jpsp` at `4f8b8d1` (`ballinger-2020-jpsp-release-2`, after `GATE: PASS` and `COLD AUDIT: PASS`, `prose_audit.json` = `0 hard / 0 soft`).  
**Independent sources:**
- **Fable (`claude-fable-5-2`, `high`):** [fable_review.md](post_review/fable_review.md) — Verdict: *Major revision* (7 major, 10 moderate, 19 polish; 25 rubric proposals).
- **Astra (`gpt-6.2-astra`, `high`):** [astra_review.md](post_review/astra_review.md) — Verdict: *Targeted substantive revision* (5 major, 8 moderate, 4 minor; 12 rubric proposals + `audit_prose.py` / `BRIEFS.md` companion proposals).
- **ReviScope (`gpt-6.2-sol`, `high` + `claude-opus-5-5`, `high`, `social_psychology` profile):** [review.md](post_review/reviscope_review.md) and [review.json](post_review/reviscope_review.md) — 51 verified `llm_supported` unmerged findings (29 major, 22 minor; all 9 review modules + all verification modules + `reader` completed; only `editorial` errored).

> [!IMPORTANT]
> The repository checkout remained untouched. None of the three reviewers disputed the underlying statistical estimates or registered verdict labels; **every critical remaining flaw is a reporting, framing, provenance, or exhibit-design failure that slipped through `0 hard / 0 soft` in `prose_audit.json` and all five Step 6A–6E rounds.**

---

## 1. Cross-Reviewer Synthesis: What Slipped Past Steps 5–6E

### A. Three-way convergence (flagged independently by Fable, Astra, and ReviScope)

| # | Residual defect in finished paper | Fable | Astra | ReviScope | Why [style_and_editorial.md](../../../rubrics/style_and_editorial.md) missed it |
|---|---|---|---|---|---|
| **1** | **Cross-unit arithmetic on group valuing:** subtracting `0.74` SD from `1.06` (raw+SD mixed units) is reported as `"0.32 points"` (§4.3) and compared to a `0.529` half-reference (Table S11). | P6 | Major #1 | Minor `CVL-04` | §2.4 / M4 check signs and bound digits, not whether an operation (difference, ratio, attenuation) spans incompatible units. |
| **2** | **Non-independent "corroboration" in Study 4:** Study 4's identity-concerns contrast comes from the same participants driving the pooled belonging/bias shift (*r* = .82 with bias expectations, p. 43 fn. 12), yet Discussion presents it as independent corroboration. | R5 | Mod #4 | Major `C06`, `CV-02` | No rule requiring dependence disclosure when a secondary outcome shares participants/variance with a headline finding. |
| **3** | **Mislabelled `0.179` SD yardstick & knife-edge rule:** Ballinger & Crocker's `0.179` SD is a *design-sensitivity* ROPE, not an author-chosen equivalence threshold; an interval that barely excludes zero lands near a design-sensitivity bound almost by construction, and belonging (0.197) vs. bias (0.168) turns on 0.018 SD. | M3 | Mod #1 | Major `STAT-01`, `STAT-16` | No rule requiring a yardstick's label to match its provenance, or requiring disclosure when a nearby tested threshold changes the readout (at `0.20`, belonging drops from *fails* to *weakens*). |
| **4** | **Study 1 party-by-time test (`F(2, 6246) = 16.61`):** attributed to the original *script* omitting the linear term (the script printed both; the *article* omitted the *p* = .82 linear term), computed ad hoc in Step 4B after registration using respondent-level OLS (unlike Study 1's wave-level inference), listed as `"not run"` in Table S19, and parsed via regex from a free-text judgement string in `setup.R`. | M6 | Major #5 | Major `STAT-04`, Minor `CSA-08` | No evidence standard for author-omission claims (requiring the omitted statistic and exact actor); A1 ("no hand-typed digits") is bypassable by regex-parsing prose fields; no rule reconciling ad-hoc audit computations with Supplement D / "not run" ledgers. |
| **5** | **Unstated convergence rule driving half the ratings & buried alternatives:** zero-divergence rule (`0` divergences in 20,000 draws) appears only in Table S1, yet drives 3 of 6 `Indeterminate` ratings; completed two-stage REML minority-valuing results are omitted from the Abstract. | M4 | Mod #5 | Major `C11`, `STAT-11` | §2.6 requires explaining tests "introduced" in main text; because the gate was never introduced in main prose, the rule never fired. |
| **6** | **Sample-flow gaps & unreconciled pooled *N*s:** `N = 1,998` (Abstract), `n = 1,417` (§2), and `n = 1,354` (§4.1) appear without an early bridge; Table S7 promises Study 6p & Study 7 flows but omits individual rows for both. | R2 | Mod #6 | Major `SCS-03` | No check matching promised supplement exhibits against actual row coverage, nor an upfront recurring-quantity reconciliation table. |
| **7** | **Stale contributor/release status in final PDF:** Table S21 labels Steps 6E and 7 `"Assigned (post-polish verification)"` while `SIGNOFF.md` / main text contain pending human sign-off fields alongside claims of an available deposit. | P12 | Mod #8 | Minor `CSA-10` | §2.1 / A11 / M13 collapse ongoing workflow state, rendered-PDF freeze time, cold-audit status, and human sign-off without a lifecycle boundary. |
| **8** | **Study 1 early-wave endpoint pair written as a range:** `"from 2008 to 2014 (−0.11 to −0.07 SD)"` hides 2012's higher mean (`−0.024` SD). | P10 | Minor #1 | Minor `STAT-20` | Step 6E flagged this as "optional, not counted" to avoid triggering a fourth gate loop, so it shipped. |

### B. Two-way convergence & highest-signal unique catches

| Finding | Caught by | Core issue |
|---|---|---|
| **Title claims a printed original result & omits population/vignette** | Fable M1, Astra Minor #2, ReviScope `contribution:D1/D2` | Ballinger & Crocker (p. 78) already wrote that multicultural framing *"increased Whites' expectations of encountering bias and reduced their feelings of belonging"*. Calling the reproduction's title *"Multicultural Vignettes Raise Anticipated Bias and Lower Belonging"* claims their printed direction without naming White respondents or the bundled employment vignette. |
| **`"65 values flagged as not reproducible"` hides 60 numerical matches** | Fable M2 *(high-impact unique)* | Of 65 values called `"not reproducible"`, **60 match printed values numerically** (`329/342 = 96%` numerical agreement; 36 had 1–14 divergent transitions with `R-hat ≤ 1.0005`, 24 were our own target-table label mismatch). Mixing diagnostic eligibility with numerical non-reproducibility is unfair to the original authors. |
| **No claim-by-claim outcome in the main text** | Fable M5 *(rubric-induced)* | §2.5's ban on formal rating tables in the main text left readers with no single place showing all six focal claims alongside their outcomes; Table 2 shows 11 rows without mapping them to claims. |
| **Study 7 Table S15 mislabels timing rows** | Astra Major #4, ReviScope `STAT-06` | Rows labelled `"MC minus CB (post-treatment)"` (`n = 82/83`) actually pool both pre- and post-treatment counterbalance orders; only the second block (`n = 36/39`) is post-only. |
| **Ineligible pre/post rescaling attribution + 4 values of one BF** | Astra Major #2, Fable R2 | §4 presents `1,872.98 → 3,987` as the effect of rescaling political ideology even though the unrescaled reference fit failed convergence; calls `87.53` (registered refit) the `"unrescaled rerun"` (script rerun = `80.081`). |
| **Group inclusion conflated with felt personal inclusion** | Astra Major #3 | §4.4 writes `"White respondents felt 1.26 ... points less included"` for a manipulation-check item rating whether the company included *Whites in its definition of diversity*. |
| **Interaction reported as main-effect association** | Astra Mod #4, ReviScope `STAT-07` | Discussion turns the policy × conservatism interaction (`+0.104`) into `"a positive association between conservatism and anticipated bias"`. |
| **`"Both reporting mismatches proved harmless"` over-broad** | Astra Mod #7, ReviScope `STAT-12` | Ignores near-threshold BF gaps (`0.174` log-BF) and that the 757-coefficient interval check tested zero-inclusion only, not every threshold/endpoint. |
| **Study 1 `"non-Hispanic White"` marked `"Exact"` despite missing Hispanic field** | Astra Mod #6, ReviScope `design:D1` | Table S10 marks target descriptions naming `"non-Hispanic White"` as `"Exact"` without qualifying that the extract verifies only the White race category. |
| **Stale standalone PNG figures diverge from rendered PDF figures** | Fable P17 *(high-impact unique)* | Tracked `manuscript/figures/pooled-threat.png` still says `"Harm margin (0.179)"` (ruled out in 6A E01) and `"colorblind"` (US spelling), whereas `manuscript.qmd` embeds freshly drawn inline plots. |
| **Scorecard misdescribes `C3-A` as omnibus four-indicator** | ReviScope `STAT-13` | Supplement scorecard attributes unresolved White inclusion/valuing to an omnibus four-indicator fit, although they are univariate fits. |
| **Abstract coding-error placement implies causation** | Fable M7 | Naming the three coding errors immediately before the belonging/bias headline implies the errors caused the reversal (actually Study 4 rescaling *increased* null support `79.27 → 104.31`). |

---

## 2. Why Steps 5–6E Churned (and Why `audit_prose.py` Said `0 / 0` Four Times)

Both Fable and Astra converged on the exact structural cause of the 26 (6A) → 28 (6C) → 6 + 1 + 1 (6E) review churn:

1. **Automated checks have near-zero discriminating power against real editorial defects.** `prose_audit.json` returned `0 hard / 0 soft` after Step 5 (`4,731` words), after Step 6B (`5,199` words, 283-word rendered abstract, 110-page supplement), after Step 6D (`4,639` words, 6 regressions), and at release (`4,711` words). Source-level abstract word count stripped inline R expressions (`203` vs. `283` rendered); rendered metrics ignored `supplement.html`; exact-duplicate checks missed 35-word near-duplicates; global sentence-length means (`21–22`) hid 10-statistic dense paragraphs.
2. **Accuracy-first before structure-first created a bloat → slash → regression oscillation.**
   - Step 5 had no saved, checked outline defining recurring baselines, yardsticks, sample flows, or claims.
   - Step 6B resolved 26 accuracy findings by propagating each fix across 4–6 sections (`manuscript.qmd` grew from `5,736` to `6,890` source words; `supplement.qmd` grew 63% to 110 rendered pages).
   - Step 6C demanded cutting the repetition and pipeline jargon.
   - Step 6D cut ~1,150 words holistically — and without a **"protected statements" list** from 6B, compression dropped E10/E19 disclosures, invented `"Before opening their data"`, swapped a rescaled BF label, broke mutually exclusive counts, and stripped single-study stress-prior scope (`G1`–`G6`, `R1`, `R2`).
   - Step 6E performed a fresh full-document read each time instead of a diff + protected-list check, causing three loops while still shipping four known `"optional"` defects (`P10`, `P12`, `P13`, `87.53` label).
3. **The style guide itself breaks its own rules.** [style_and_editorial.md](../../../rubrics/style_and_editorial.md) repeats the verdict-category ban in five places, packs ~260 words of Quarto syntax and helper names into §2.11, lists study-specific scars from prior papers (`"floor effects"`, `"draw gate"`, `"comparing mediators to outcomes"`) instead of general reader tests, and contains conflicting rules (e.g., `"at most one qualification per claim"` vs. HARD penalties for missing scope in Discussion/Social Impact; `"state a point once"` vs. standalone abstracts/exhibits).

---

## 3. Prioritized Proposals to Sharpen `rubrics/style_and_editorial.md`

### Tier 1 — High-Consensus, High-Impact Additions (Strong Agreement Across Reviewers)

1. **Semantic integrity over numbers (expand M2 / M4 / M5):**
   - **Common-unit comparability:** Never report a difference, ratio, attenuation, or retained fraction across unlike units, samples, or specifications; when a correction fixes units, report the defective original with its unit defect and interpret only the corrected estimate.
   - **Reference provenance & paired eligibility:** Where multiple legitimate values share a model name (printed, script rerun, registered reference refit, corrected fit, independent recode), define the naming convention once, carry the reference label with the number across edits, and claim an effect of a change *only* for an eligible paired comparison.
   - **Construct, referent & actor precision:** Verify subject–verb–object against the actual item, model term, or source document — distinguishing group judgement vs. personal feeling, main effect vs. policy × moderator interaction vs. order contrast, and original authors vs. article vs. released script vs. reproduction runner.
   - **Non-independence of corroboration:** When a secondary or "corroborating" outcome comes from the same participants/study as a headline result, disclose the shared sample and inter-outcome correlation.
2. **Yardsticks, decision rules & Bayes-factor clarity (new §2 rule):**
   - Define every decision-bearing threshold, margin, or convergence rule once *before* the first result that uses it (what it is, who set it and for what purpose, and what triggers pass/fail), using one accurate provenance-faithful name throughout.
   - Report the plain directional estimate and interval first, followed by the yardstick comparison; disclose if a nearby tested threshold flips the headline readout.
   - Distinguish Bayes-factor direction (`BF₀₁` vs. `BF₁₀`), numerator hypothesis (two-sided vs. directional), and posterior direction; derive reciprocals before rounding and link reciprocal displays explicitly.
3. **Contribution-accurate title & abstract (tighten §1):**
   - Title and abstract lead must state what *this reproduction adds*. If the headline direction was already printed or acknowledged by the original authors, state that explicitly and frame the update as one of decision rule, prior sensitivity, or interpretation.
   - Include population and design scope in the title whenever omitting them changes the meaning (e.g., White respondents, vignette).
   - Any coding error named in the abstract must state its substantive consequence in the same sentence so readers do not assume errors caused unrelated reversals.
4. **Canonical location & protected distinctions across revisions (tighten §2.8 & §3):**
   - Every fact, qualification, and credit has *one* canonical home (where its result is reported); revisions fix at that home rather than scattering copies across 4–6 sections (length-neutral unless fixing an omission).
   - Step 6B ends its disposition with a compact **Protected Distinctions** list (disclosures, reference labels, scope bounds, strongest counterexamples) that Step 6D may reword freely but must not drop, invert, or merge inaccurately.
   - When compressing evidence or using `"only"`, `"all"`, `"every"`, `"harmless"`, counts, or ranges, verify exact set membership and the strongest contrary member before deleting detail.
5. **Exhibit self-sufficiency & Supplement readability standard (replace mechanical §2.11 bloat):**
   - **Cover-the-prose exhibit test:** Review every table/figure with surrounding prose hidden, reconstructing one representative row of *each distinct row class* plus one failure/exception (direction, referent, population, group-count order, units, interval family, decision rule, source key). Enforce one kind of quantity per column, mutually exclusive role labels, and a visible difference/decision change in every comparison row. When a headline is pooled across studies, include a per-study display (main or supplement).
   - **Reader-facing supplement:** Keep frozen/registered verbatim text in one appendix or linked release tag rather than narrow 4-word table columns requiring apologetic footnotes; use keyed notes for repeated failure statuses; distinguish failed vs. infeasible in `"withstood k of n"` counts; keep multi-page raw package lockfiles in the repository with a pointer.
6. **Evidence standard for omission/error claims & post-registration provenance (tighten M5 / M6):**
   - Any claim that the original authors omitted or miscoded something must state what they wrote (with structural locator), the omitted statistic (e.g., *p* = .82), and its substantive consequence.
   - Any number computed after registration (including during audit) must be labelled retrospective in the sentence reporting it, logged in Supplement D, reconciled against "not run" tables, and stored as a typed JSON field (never regex-parsed from prose).
7. **Dated lifecycle & provenance boundaries (tighten §2.1 / M13):**
   - Distinguish planned remit vs. observed access (never drop a boundary breach during compression), assigned vs. completed roles, automated checks vs. human sign-off, and full recomputation vs. compare-only re-comparison under revised tolerances.
8. **Reorganize & declutter [style_and_editorial.md](../../../rubrics/style_and_editorial.md) itself (Fable B5 / Astra Medium-Low):**
   - Collapse into 4 non-redundant parts: (1) Reader outcomes (what a reader must recover), (2) Placement (main text vs. supplement vs. repo), (3) General HARD defect families (no study-specific scars), (4) Concise checklist. Move Quarto div syntax and helper function names (`tbl_registered_checks()`, `repro_exact_printed()`) to template docs; let `BRIEFS.md` point to the rubric rather than restating 900 words of it.
   - Replace `"at most one qualification per claim"` with canonical-home qualification; allow small tables/lists for decision rules and sample flows in Methods; require Social Impact to confront the specific real-world misreading invited by *this paper's own headline* without re-narrating Results.

---

### Tier 2 — Companion Improvements Outside the Rubric

#### A. [audit_prose.py](../../../scripts/audit_prose.py) (Making automated checks actually catch defects)
1. **Audit rendered surfaces on *both* documents:** measure rendered abstract words (not inline-stripped source), rendered captions/exhibit notes, supplement page count, pages per table, blank-page ratio, `snake_case` leakage in rendered tables, bold inside running prose, and empty/blank rule-threshold cells.
2. **Replace weak proxies with real density & drift checks:** near-duplicate sentence detection (token Jaccard, catching 35-word near-repeats), local statistics-per-paragraph density (worst 5 paragraphs), maintained pipeline-jargon list (`native`, `gate`, `frame`, `delivered`, `runner`, `target table`, `harmonised`), stale status words (`Assigned`, `pending`), and stale tracked figure files (`manuscript/figures/*.png` vs. embedded render figures).
3. **Close provenance loopholes:** forbid helper functions from regex-scraping numeric values out of free-text prose fields (`b12_summary()`, `b11_checked_count()`); declare explicitly in `prose_audit.json` which checks are mechanical vs. semantic (`0/0` = `"no triggered mechanical checks"`).
4. **Lifecycle-aware A11:** allow `[[HUMAN SIGN-OFF]]` at handoff, fail on unresolved placeholders only at submission export.

#### B. [BRIEFS.md](../../../BRIEFS.md) (Steps 5–6E)
1. **Saved Step 5 outline artifact:** require Step 5 to save a brief outline naming each headline comparison, canonical baselines/yardsticks, sample-flow bridge, strongest counterexample, and exhibit plan before drafting.
2. **Scope 6E to the diff + Protected Distinctions list:** prevent infinite full-paper re-reads while allowing verified fixes for consequential inherited errors or mechanical polish without restarting a full round; separate prose polish from release packaging (`README`/`codecheck`/`replay.json`) or add a post-Step-7 release-status addendum/refresh rule so Table S21 is not stale at release.

---

## 4. Five Design Decisions Needing Your Call

These five proposals reverse or substantially reshape deliberate v1.0 pipeline choices rather than being routine tightenings:

1. **Main-text claim summary table (Fable A5 vs. current §2.5):** Relax §2.5 to allow **one compact claim-by-claim summary table in the main text** (plain-English claim, concrete finding, and formal rating label defined in the note) while keeping verdict category words out of running prose?
2. **Numerical agreement vs. diagnostic eligibility in headline reproduction counts (Fable A4; touches `result_contract.md`):** Separate *numerical agreement* (e.g., `329/342 = 96%` matching printed values) from *diagnostic eligibility* (`36` + `4` convergence flags with `1–14` divergences, `R-hat ≤ 1.001`), and keep internal target-table label mismatches (`29` flags) out of headline counts?
3. **Step 6 review ordering (Fable B1 vs. current 6A→6B→6C→6D):** Keep `Accuracy (6A/6B) → Editorial (6C/6D)` hardened by a saved Step 5 outline + 6B Protected Distinctions list (Astra's preference), **or** move structural/parsimony review *ahead* of accuracy (Fable's preference: structure first, accuracy second, diff-scoped polish/gate third)?
4. **Drop or demote low-signal automated prose rules (Fable C1–C2 & Astra Low):** Remove the banned stock-phrase regex and global sentence-length targets (`≤ 26` mean, `≤ 25% > 35` words) from the rubric in favour of local paragraph density, near-duplicate overlap, and pipeline-jargon checks?
5. **Reopen `ballinger-2020-jpsp` manuscript or keep release-2 as benchmark baseline?** The substantive defects found above (cross-unit `0.32 points`, ineligible `1,872.98 → 3,987` rescaling attribution, Study 6 group-vs-felt inclusion, Study 7 Table S15 timing labels, Study 1 article-vs-script omission + `p = .82`, stale tracked `manuscript/figures/*.png`, `65` vs. `60` matching reproduction counts) are real improvements if you plan to submit this paper — or we can apply the rubric sharpenings first and decide separately whether to run a targeted manuscript refresh on `ballinger-2020-jpsp` (remembering wording-only edits need `make check` + `make manifest`, not a new 22-hour cold recomputation!).
