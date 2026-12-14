# Rubric 3: Style and Editorial Standards (v1.2)

Four parts: (1) reader outcomes for title, abstract, and prose; (2) the main-text versus supplement boundary, semantic integrity, and exhibits; (3) the Step 5–6 blueprint, accuracy, and subtractive-polish workflow; and (4) the checklist. Quarto configuration and helper syntax live in `templates/`, not here.

---

## 1. Reader Outcomes: Title, Abstract, and Voice

### 1.1 Title
Write one declarative, finding-first title (aim for ≤ 18 words) stating what **this reproduction establishes**.
- Favour one naturally phrased central finding; avoid stacked nouns or trying to squeeze every qualification and citation into the title.
- Do not present a direction or caveat the original authors already printed as though this reproduction discovered it; when the update lies in the decision rule, estimation, or causal scope rather than the raw sign, say so.
- Name the target population and design scope whenever omitting them would overgeneralise the finding.
- Avoid stance titles (*"Challenging..."*, *"Revisiting..."*), redundant subtitles, and absence overclaims when intervals straddle zero.

### 1.2 Abstract (Style D, concept first)

Write for a researcher in a neighbouring field who has never read the paper. **What should they now believe about the phenomenon, and why?** Choose the most consequential answer, even when it confirms the original conclusion. Test it against the strongest contrary finding before drafting.

- **Start with the question.** In the opening lines, make clear who or what was studied, what was compared, and what the original authors found. Describe the outcome in everyday language. For example, explain “sharing discernment” as the difference between how willing people said they were to share true stories and false ones.
- **Follow that question through the reanalysis.** Say briefly how we checked the original result and whether we could reproduce it. Explain in ordinary language why the check matters and what it adds to what the authors already showed. End with the specific inference readers can draw and the most important limit on it.
- **Select whole findings.** Include another result if leaving it out would give a misleading impression of the paper. Explain how it qualifies or extends the main finding. Leave the full set of claims and routine technical details (source locations, match counts, diagnostics, software, and registration procedures) in the body or supplement. State material limits on reproduction, including translation or partial coverage, plainly. If an error matters to the conclusion, report its effect alongside it; leave inconsequential errors in Computational Reproduction or the supplement.
- **Write the argument first, without statistics.** Restore only quantities that change how a reader understands the magnitude or scope, usually one comparison. Explain each in words with its unit and reference group. If a result needs too many qualifications, narrow the claim or leave the whole comparison in Results. Never drop an essential denominator or turn uncertainty into evidence of absence.

**Check the rendered abstract.** After one reading, can a colleague explain in their own words what we learnt and why the evidence goes only so far? They should be able to do this without reciting figures or translating technical labels. If they can only list results, rewrite around the question. Aim for 160–210 rendered words (usual range 140–230). A word count cannot establish clarity.

### 1.3 Prose, Voice, and Readability
- **Register:** British English throughout (including headers, captions, and figures: *standardised*, *normalised*, *behaviour*), APA 7, first-person plural, active voice, and a neutral matter-of-fact tone with no patronising praise (*"deserves credit"*, *"candidly noted"*).
- **Direct, journal-native prose:** Write like a *Nature Human Behaviour*, *JPSP*, or *Psychological Science* article—not an internal audit report. Keep sentences varied and direct (aim for mean sentence length ≤ 24 words, fewer than 12% of sentences above 35 words, and prose paragraphs under ~175 words). Open every paragraph with what it establishes. Order Results and Discussion by how much each finding should shift a reader's belief, never by check ID.
- **Zero pipeline vocabulary in main text OR main tables:**
  - Keep formal verdict categories (`Robust`, `Qualified`, `Fragile`, `Not supported`, `Indeterminate`, `Untested`) out of running prose—describe what held, what shifted, by how much, and why.
  - Keep internal IDs (`C1`, `T1-01`, `T2-01`, `B1`, `X-01`, `PX-01`, `F1`, `SC1`) and internal scoring labels (`Core`, `Sensitivity (changed estimand)`, `outcome-blind`, `prior-informed`, `same-estimand`, `Left est.`, `Right est.`) out of main-text prose, headings, **and main-text tables**—use plain descriptive names in main text/tables and place the ID crosswalk in Supplement Section A.
  - Never narrate internal agent orchestration, memo consolidation, synthetic-data execution checks, tool-call counts, or internal jargon (*locked checks*, *anchor*, *Tier 1*, *cells*, *legs*, *gates*, *frames*, *delivered-basis*, *runner*, *target table*, *oriented*, *decision-bearing*, *verification layers*, *clean-room*, *half-estimate*). Ask: *"Would a domain journal reader recognise this phrase without knowing our workflow?"* If not, rewrite or move to the supplement.
  - Keep raw study paths, variable codes, and code-font formatting off ordinary numbers in main prose.
- **State each point once and do not recite exhibits:** State each substantive finding, limitation, or credit once where it belongs rather than repeating disclaimers across Introduction, Results, Discussion, and Social Impact. When an adjacent table or figure already shows estimates and confidence intervals, state the pattern, direction, and headline magnitude in prose without re-listing every bracketed interval.
- **Dynamic binding:** Every empirical number, fit status, and label comes from saved results through the report helpers, never hand-typed and never regex-scraped from free-text prose fields.

---

## 2. Main-Text Boundary, Semantic Integrity, and Exhibits

### 2.1 Article vs. Audit Record (Exception-Only Main Text)
The **main text** is a concise scientific article (**target 3,000–3,800 whitespace words including main-text tables**, excluding Statements and References; flag > 4,200). The **Supplement (Sections A–F)** is the exhaustive, dynamically bound audit record. Do not duplicate the audit record inside the article.

- **Get to Results quickly (Methods + Computational Reproduction ≤ 1,000 whitespace words combined):** Readers should reach the first Result by page 2–3, not page 5–6.
  - **Introduction (~250–350 words):** Motivate the scientific question, explain why this study warrants a robustness reproduction (including relevant prior critiques), and preview the scope in one or two sentences—do **not** summarise the results a second time.
  - **Methods (~500–650 words including Table 1):** Summarise the original design, key sample sizes, measures, models, and authors' stated caveats concisely. Introduce AI authorship and pre-registration in 2–3 plain sentences (if an external review had an actual access breach, disclose it plainly in one sentence without tool-call tallies). Present the planned reanalyses once in plain-English **Table 1** without repeating all checks in a preceding paragraph. Define only the decision thresholds actually used in main-text Results.
  - **Computational Reproduction (~250–350 words):** Lead directly with whether focal claims reproduced, any translation from unavailable software or partial data coverage, consequential author-code errors, material reporting discrepancies, and convergence failures that affect substantive conclusions.
- **Strictly Supplement-only (never narrate in main prose unless a failure changed a focal conclusion):**
  - Multi-agent orchestration (planning memos, synthesising models, synthetic-data verification, tool-call/quarantine tallies, and candidate caps).
  - Non-events and unused contingencies (zero third-party software bugs, zero failed bootstrap draws, zero Monte Carlo matches, non-triggered fallback models, auxiliary dead-code errors affecting no focal result).
  - Pipeline-internal bookkeeping (e.g., target-table label mismatches, full target-by-target concordance arithmetic, cross-implementation machine-tolerance partitions, and sub-print rounding differences).
  - Arbitrary descriptive heuristics (`0.5×` baseline estimate or `1.5×` interval width) whenever the original paper specifies no genuine smallest effect size of interest—keep that mechanical scorecard strictly in Supplement Sections A and C, and interpret confidence intervals directly in main prose.
  - Internal check/claim IDs, standing/estimand/blinding taxonomies, and full operational specifications.

### 2.2 Semantic Integrity Over Numbers
1. **Common-unit comparability:** Never subtract, divide, or compare estimates across incompatible units, samples, or specifications. When a correction fixes broken standardisation or unit mismatches, state the defective original estimate with its unit defect once and interpret only the corrected scale.
2. **Baseline clarity and paired attribution:** Where multiple bases exist for one model (printed value, rerun, corrected fit, independent recode), distinguish them cleanly once and attribute a shift to an analytical change **only** when a valid paired comparison isolates that change.
3. **Construct, referent, and actor precision:** Check every subject, verb, and object against the exact measured item, model term, and source document. Distinguish perceived group treatment from personal feeling, main effects from interactions, and original authors from scripts or translation layers. Keep one consistent sign convention across abstract, prose, tables, and figures.
4. **Non-independent secondary outcomes:** Whenever a secondary or corroborating outcome comes from the same participants as a headline finding, note the shared sample concisely rather than presenting it as independent replication.
5. **Thresholds and Bayes-factor clarity:** Define any substantive threshold, equivalence margin, or non-standard convergence criterion once *before* the first result that invokes it—stating where it came from and what it tests—without mislabelling a design-sensitivity bound as an author-chosen smallest effect size of interest. Report the plain estimate and interval before comparing it to the margin. Keep Bayes-factor direction (`BF₀₁` vs. `BF₁₀`) consistent per claim type, compute reciprocals before rounding, and never leave bare unlabelled Bayes factors.
6. **Honest reproduction reporting:** Never call Monte Carlo-toleranced matches *"exact at printed precision"*, never conflate numerical agreement with failed convergence diagnostics, and never claim native original-code execution when scripts were translated or absent (`methods_recode`), or complete coverage when data were restricted. State actual author-code errors, translation, absence of original code (dual Methods-based clean-room reconstruction), partial coverage, and material convergence failures plainly in main text; document full target-by-target numerical versus diagnostic partitions in Supplement Section B.
7. **Evidence, retrospective provenance, and lifecycle honesty:**
   - Any claim that the original authors omitted or miscoded something must cite the exact original section/page (noting manuscript-vs-journal pagination once if they differ), the omitted or corrected statistic, and why it matters.
   - Identify analyses conceived after registration as exploratory (or retrospective) when first reporting them, log them in Supplement Section D, and keep that distinction clear throughout without presenting them as altering registered conclusions.
   - Close small, self-contained analytical gaps via Step 4A → 4B rather than caveating around them.
   - Maintain crisp lifecycle boundaries: never hide a documented blinding/access breach, distinguish automated checks from pending human sign-off, and verify every quantitative set statement (*"only"*, *"all"*, *"none"*, counts, ranges) against exact membership.

### 2.3 Exhibits, Discussion, and Social Impact
- **Each exhibit earns its place:**
  - **Table 1 (Methods):** Compact plain-English overview of the planned reanalyses (plain descriptive name, assumption/threat tested, analytical change, plain role such as *Primary reanalysis* or *Sensitivity*; note prior-informed checks concisely if relevant). No internal IDs or scoring-engine strings.
  - **Figures (Results):** Open Results with a crisp headline figure from saved results in one sign convention. When a headline result is pooled across studies, include a per-study visual display (in main text or Supplement C).
  - **Table 2 (Results, compact comparison table):** Include only rows where a reanalysis provides an informative comparison (drop rows where original and reanalysis are identical to displayed precision or merely restate a figure without adding numbers). Use truthful column headers naming what is compared (e.g., *Original* vs. *Reanalysis*, or explicit comparator names), one quantity type per column, and concise notes (≤ 80 words).
  - **Cover-the-prose exhibit test & APA 7 formatting:** Every table and figure must be numbered, carry an APA 7 short title above the exhibit (bold label on line 1, italicised short title ≤ 65 words on line 2) and a concise `*Note.*` block beneath it (≤ 80 words), and be understandable on its own (direction, population, units, sample sizes, interval family, and key exceptions). Remove stale unreferenced figure files from `manuscript/figures/`.
- **Discussion (~400–550 words):** Open directly with **theoretical and substantive interpretation**—what the evidence changes relative to prior literature and why—not a fourth summary list of Results. Address limitations of both the original study and this reproduction concisely.
- **Social Impact and Responsibility (~180–260 words):** Reflect concisely on **both**:
  1. **Substantive stakes:** who might act on the target study's headline and what real-world misreadings this evidence guards against; and
  2. **AI-authored reproduction responsibility:** the specific risks, limits, and safeguards of an automated multi-model reproduction (over-trusting automated verdicts, reputational harm from misreading technical errors as misconduct, dependence on released data/rules, and the need for human scholarly oversight and sign-off), without re-narrating Results.
- **Statements:** Keep AI Authorship & CRediT brief (2–3 sentences referring to Supplement Section F) and point the Transparency Statement to Supplement Section B for detailed sample-flow tables rather than writing 200-word semicolon ledgers.

### 2.4 Reader-Facing Supplement (Sections A–F)
Cite every supplement section from the main text and house the complete audit record cleanly:
- **Section A:** Registration record, full decision-rule hierarchy (including any descriptive `0.5×`/`1.5×` mechanical thresholds), formal claim-level scorecard, verbatim claims, and the **ID Crosswalk** mapping main-text plain check names to `T1-xx` / `C1`–`Ck` / standing / estimand / blinding.
- **Section B:** Full sample-flow table, concordance tolerances (printed rounding vs. rounding + 3 × MCSE), numerical agreement vs. diagnostic eligibility counts, software/translation mappings, runtime/bookkeeping notes, and complete value-by-value concordance.
- **Section C:** Complete results across every registered check, convergence/bootstrap diagnostics, unused fallbacks, and operational specifications.
- **Section D:** Post-registration retrospective diagnostics and post-lock external candidate triage.
- **Section E:** External review (ReviScope) tool-call blinding audit counts, candidate routing (`X-` vs. `PX-`), proposals considered and not run, and recorded disagreements.
- **Section F:** AI models, providers, effort settings, stage statuses, CRediT contributions, and pinned runtime summary.
- **Layout hygiene:** Use `Table S1` / `Figure S1` numbering and `S1`–`S...` pagination; set wide tables in landscape; keep `snake_case` field names out of rendered tables, bold phrases out of running supplement paragraphs, blank threshold cells out of rule descriptions, and stale workflow statuses (*"Assigned"*, *"pending"* outside human sign-off) out of final tables.

---

## 3. Step 5–6 Blueprint, Accuracy, and Subtractive-Polish Workflow

To prevent checklist-shaped drafts and accuracy-review bloat, writing and review run in two phases across three independent model families:

### Step 5 — Gated Pre-Draft Blueprint and Draft
1. **5A — Pre-Draft Blueprint (Neon):** Before writing any prose, drafts a 1-page (`≤ 650` words) Selection & Exclusion Blueprint (`review/editorial/blueprint.md`) specifying:
   - Central inference in 1–2 plain sentences (≤ 40 words total, zero numbers).
   - Indicative section whitespace-word budgets (total 3,000–3,800; Methods + Computational Reproduction ≤ 1,000 combined).
   - Explicit **Supplement-Only Exclusion List** (tempting audit details banned from main text).
   - Argument sketch in 8–12 short bullets (for each substantive finding: the question it resolves, the evidence that answers it, and the exhibit carrying the detail), main-table selection (plain-English Table 1 wording; informative Table 2 comparisons only), and recurring concepts where terminology could mislead—leaving paragraph boundaries and phrasing to the writer.
2. **5B — Blueprint Gate & Trim (Fable):** Fast single-turn editorial review of `blueprint.md` before drafting begins. Trims procedural bloat, combines related findings where they answer one question, replaces any seeded pipeline terms directly in `review/editorial/blueprint.md`, and logs changes in `review/editorial/blueprint_gate.md` (`BLUEPRINT: PASS`).
3. **5C — Manuscript and Supplement Draft (Neon):** Drafts `manuscript/manuscript.qmd`, `manuscript/supplement.qmd`, `manuscript/refs.bib`, and `review/reference_check.json` to the approved blueprint, binding every number dynamically and verifying zero hard audit failures.

### Step 6 — Accuracy Audit, Capped Claims Ledger, Direct Subtractive Polish, Diff-Gate, and Packaging
1. **6A — Independent Accuracy & Spine Audit (Astra):** Cold-reads `abstract.txt` first, then audits 5C's rendered PDFs and snapshots against saved results, `intake/paper.pdf`, the registered plan, and `step4_code_audit.md` (`review/editorial/round1_review.md`). Quotations verified by `review_text.py verify`.
   - **Recalibrated `HARD` severity:** `HARD` is reserved for defects causing a **false substantive belief about a focal claim**, wrong numbers/signs/units/labels, mislabelled provenance/attribution, unlabelled retrospective numbers, or hidden material breaches/partial scope. Route record-precision details (sub-print rounding, granular concordance partitions, non-focal anomalies, secondary diagnostic thresholds) to **Supplement A–F** by default.
   - **Action tags & `CUT` nominations:** Tag each finding `correct`, `move_to_supplement`, `delete`, or `add_minimal` at one home, and explicitly nominate 3–5 bloated or pipeline-leaky main-text passages to cut or move to the supplement.
2. **6B — Accuracy Revision & Capped Claims Ledger (Neon):** Fixes `6A` findings (routing record-precision details to Supplement A–F by default, logging the section-by-section main-text word delta rather than blindly adding clauses). Writes `review/editorial/round1_disposition.md` ending with a **Claims Ledger** capped at **at most 8 concise, meaning-level invariants** (`#1`–`#8`):
   - Protect scientific *meaning*—never exact phrasing, 4-decimal numbers, or prose duplication of numbers already in an exhibit.
   - Tag each entry as either **Main-text invariant** (must hold in main text/abstract/exhibits) or **Conditional qualifier** (*"if comparison X appears in main text, include qualifier Y; otherwise X and Y may live in Supplement"*).
   - Record-precision items belong in Supplement A–F and do not occupy main-text Claims Ledger slots.
3. **6C — Direct Subtractive Editorial Polish (Fable):** Works in two phases in a single turn:
   - *Phase 1 (cold read):* Reads ONLY post-6B rendered PDFs (rasterised in `/tmp`) and this rubric first; records cold impressions of Title, Style D Abstract, pacing to Results, pipeline leaks, exhibits, and Discussion in `review/editorial/editorial_polish.md`.
   - *Phase 2 (direct subtractive edit):* Opens `round1_disposition.md` (Claims Ledger), `results/prose_audit.json`, `results/verdicts.json`, `intake/paper.pdf`, and `manuscript/` sources. **Directly edits `manuscript/manuscript.qmd`, `manuscript/supplement.qmd`, and exhibit notes** to hit true journal quality: read Results as a continuous argument, combine checks that answer the same scientific question, explain why each consequential comparison changes or strengthens the interpretation, and restore transitions wherever compression obscured reasoning. Aim for 3,000–3,800 whitespace words (Methods + Computational Reproduction ≤ 1,000), zero unexplained pipeline vocabulary, interpretation-first Discussion, and dual-focus Social Impact including AI-reproduction responsibility—treating dashboard sentence-length and paragraph-length thresholds as advisories (retaining any clear, well-paced sentence or paragraph that exceeds them). Has explicit authority to **demote low-value diagnostics/secondary comparisons to Supplement** (updating pointers) while preserving every inline dynamic binding and every Claims Ledger invariant. Runs `verify_render.py`, `audit_prose.py`, and `verdict_engine.py verdicts --check`, visually inspects changed PDF pages, and logs cuts, demotions, and Claims Ledger verification in `review/editorial/editorial_polish.md`. Leaves packaging files untouched.
4. **6D — Fast Diff-Scoped Accuracy & Claims-Ledger Gate (Astra):** Independent cross-vendor check of `git diff` (`6B → 6C`), the Claims Ledger across the whole package (main text + exhibits + Supplement), `results/prose_audit.json`, and visual sanity of changed PDF pages (`review/editorial/final_gate.md`: `GATE: PASS` or `GATE: MICRO-FIX (<n> items)`). If the abstract changed, cold-reads `abstract.txt` first. Checks strictly for dropped/inverted Claims Ledger invariants, newly introduced errors/swapped modifiers, broken bindings, or visual clipping—never demanding restoration of deleted low-value audit prose or demoted secondary comparisons preserved in Supplement. Triggers at most one targeted micro-fix (`6C` for prose, or `6B` if helper code broke).
5. **6E — Release Packaging (Neon):** Non-editorial packaging turn right before Step 7: completes `README.md`, `Makefile`, `codecheck.yml`, `replay.json`, `SIGNOFF.md`, and `submission/r2_checklist_and_badges.md`, and runs `make restore`, `make check`, and `verdict_engine.py verdicts --check`. Does not rewrite manuscript prose.

### General HARD Defect Families
- **Accuracy & spine audit (`6A`):** wrong number, sign, unit, or label; arithmetic across unlike units; invalid pre/post attribution; wrong construct referent or actor; undisclosed non-independent corroboration; mislabelled threshold or confused Bayes-factor direction; conflating numerical agreement with convergence failure or calling MCSE matches *"exact at printed precision"*; unsupported omission/error claim; unlabelled retrospective computation or regex-scraped prose value; over-claiming (including reading an uncertain interval as absence) or under-claiming; misrepresented partial scope, translation mode, blinding breach, or pending sign-off; missing required statements or unverified citations.
- **Direct editorial polish (`6C`) targets:** non-declarative or contribution-inaccurate title; abstract that lists results or leaves the main finding/limit unclear after one reading (§1.2); Methods and Computational Reproduction together exceeding 1,000 words or reading like an audit log; pipeline vocabulary or internal IDs in main prose or main tables; prose reciting adjacent tables/figures; fragmented check-by-check Results lacking narrative flow; Discussion opening with a fourth results recap; exhibits failing the cover-the-prose test or having > 80-word notes; Social Impact missing either substantive stakes or AI-reproduction responsibility.
- **Diff-gate regressions (`6D`):** any dropped or inverted Claims Ledger invariant; newly introduced error, swapped modifier, or broken binding in the `6B → 6C` diff; unresolved visual clipping on changed pages; or a revised abstract that fails §1.2.

---

## 4. Checklist

### Automated Structural & Mechanical Dashboard (`scripts/verify_render.py`, `scripts/audit_prose.py`)
`results/prose_audit.json` is a **mechanical and structural dashboard only**; zero advisories never certifies readability, absence of conceptual pipeline leaks, or semantic accuracy.

| ID | Hard | Criterion |
|---|---|---|
| A1 | Yes | No hand-typed empirical digits in prose (`<!-- allow-num: ... -->` for design constants); soft guard against regex-scraping numeric values from prose fields |
| A2 | Yes | Every quoted original value resolves in `intake/original_values.yaml` |
| A3 | Yes | All six outputs render (including `manuscript_with_supplement.pdf`) with pinned library, zero evaluation leaks, unresolved citations/cross-references, or PDF prime-apostrophe defects (`\d′s`), and matching HTML/DOCX numbers |
| A4 | Yes | Formal labels in tables and prose match `results/verdicts.json` |
| A11 | Yes | Required statements present, `[[HUMAN SIGN-OFF: ...]]` kept for author-only attestations, no other placeholder left |
| A5, A9, A10 | No (dashboard) | Whitespace main-text word budget (target 3,000–3,800; flag > 4,200), Methods + Computational Reproduction words (flag > 1,000 or pre-Results share > 38%), section word shares, rendered abstract length (140–230), advisory mean sentence length (> 24w) and long-sentence share (> 12% over 35w), advisory long prose paragraphs (> 175w), dense numeric paragraphs, exhibit captions (> 65w) and notes (> 80w), **main-text table IDs and pipeline taxonomy leaks**, near-duplicate sentences, uncaptioned tables, supplement HTML health (`snake_case`, inline bold, blank thresholds, stale `Assigned` status, doubled stops), stale figures, UK/US spelling, raw paths, code-font numbers, verdict words in prose, and core pipeline-jargon advisories |

### Judged
| ID | Owner | Hard | Criterion |
|---|---|---|---|
| M1 | 6A (Astra) | Yes | Each focal claim gets its strongest supported sentence, with population/design scope, credit to original authors, and live uncertainty |
| M2 | 6A (Astra) | Yes | Common-unit comparability; clear baseline attribution; numerical agreement separated from convergence failures; MCSE tolerance never called *"exact at printed precision"* |
| M3 | 6A (Astra) | Yes | Construct, referent, and actor precision; non-independent corroboration disclosed; no invented caveats |
| M4 | 6A (Astra) | Yes | Substantive thresholds and Bayes-factor directions defined accurately before first use; supplement supplies full operational specs and matches promised coverage |
| M5 | 6A (Astra) | Yes | Fair attribution with original locators; omission/error claims carry locator, statistic, and consequence; neutral tone |
| M6 | 6A (Astra) | Yes | Analyses conceived after registration identified as exploratory/retrospective when first reported, logged in Supplement D, and kept clearly distinct from registered analyses |
| M7 | 6A (Astra) | Yes | Methods accurately reflects the registered plan, translation/partial scope, actual blinding/access breaches, and pending human sign-off |
| M8 | 6A (Astra) | Yes | Abstract fairly conveys main comparison, reproducibility, update, and uncertainty; references verified in `review/reference_check.json` |
| M9 | 5B / 6C (Fable) | Yes | Declarative contribution-accurate title; main finding and limit clear after one reading of abstract (§1.2); Results reached quickly (Methods + Comp Repro ≤ 1,000 words); interpretation-first Discussion |
| M10 | 5B / 6C (Fable) | Yes | Journal-native prose and main tables free of pipeline vocabulary, internal IDs, audit-log non-events, and exhibit recitation |
| M11 | 6C (Fable) | Yes | Exhibits earn their place, pass the cover-the-prose test with APA 7 numbering/titles/concise notes (≤ 80w), crisp visuals, and readable landscape supplement tables |
| M12 | 6C (Fable) | Yes | Social Impact & Responsibility confronts both substantive real-world stakes and AI-reproduction disclaimers/risks/limits; AI authorship brief in main text and complete in Supplement F |
| M13 | 4B (Neon) | Yes | Executed specifications match the registered plan; shared assumptions, sample changes, and cross-check failure modes recorded |
| M14 | 6D (Astra) | Yes | Diff-scoped accuracy gate: every Claims Ledger invariant intact across the package; zero new errors, modifier swaps, broken bindings, or visual clipping introduced by 6C |
