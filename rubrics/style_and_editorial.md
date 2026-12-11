# Rubric 3: Style and Editorial Standards (v1.0)

Four parts: (1) what a reader must recover from title, abstract, and prose; (2) semantic integrity, placement, exhibits, and supplement standards; (3) the Step 6 review workflow and general HARD defect families; and (4) the checklist. Quarto configuration and R/Python helper syntax live in `templates/`, not here.

---

## 1. Reader Outcomes: Title, Abstract, and Voice

### 1.1 Title
Write one declarative, finding-first title stating what **this reproduction establishes**.
- Do not present a direction or caveat the original authors already printed as though this reproduction discovered it; when the update lies in the decision rule, prior calibration, estimation, or interpretation rather than the raw sign, say so.
- Name the target population and design scope whenever omitting them would overgeneralise the finding.
- Avoid stance titles (*"Challenging..."*, *"Revisiting..."*), redundant subtitles, and absence overclaims when intervals straddle zero.

### 1.2 Abstract (Style D: Concept-First, Minimal-Number)
Target **160–210 rendered words** (acceptable envelope 140–230) for a reader who opens nothing else. Write a crisp empirical argument rather than a compressed statistical ledger:
1. **Context and original claim:** One sentence stating what the original study tested, in whom, under what design, and what it concluded, attributing each claim to its actual location (e.g., original abstract vs. results).
2. **Reproduction and coding errors:** One clean sentence stating what we did (computational rerun, blind clean-room recode, registered robustness checks), the headline numerical reproduction outcome (separating numerical agreement from convergence/diagnostic flags), and the **substantive consequence** of any verified coding error in the same sentence so readers never infer that unrelated errors caused the main shift.
3. **Core update (2–3 headline numbers only):** State what shifts a reader's belief in plain English, crediting where the original authors already printed or noted the same directional pattern, and carrying only the two or three numbers that bear the argument in one consistent sign convention. Keep Bayes-factor parades, method nicknames, and stacked qualifier chains out of the abstract.
4. **What held and what remains unresolved:** One sentence grouping confirmatory findings, consequential counter-evidence or non-independent secondary outcomes, and unresolved targets or live uncertainties.
5. **Takeaway:** One sharp conceptual closing sentence on scope and practical meaning.

Keep formal verdict category labels, registration mechanics, internal IDs, and software names out of the abstract (name a package once in plain terms only if a third-party software bug is itself a core finding, noting whether it was found after registration).

*Style D pattern (general structure):*
> "[Original authors (year)] tested whether [intervention/predictor] changes [outcome] among [population, design] and concluded in their [abstract/discussion] that [headline claim]. Rerunning the released scripts and an independent recode reproduced [numerical agreement summary]; fixing [verified coding error(s)] affected [exact scope/no headline test]. Using [core registered criterion/model], [main directional/substantive update — noting what the authors had already printed — with the 2–3 core numbers in plain English]. By contrast, [grouped secondary/confirmatory results], while [key unresolved target or live uncertainty] remained open. Together, the evidence supports [calibrated conceptual conclusion within population and design scope]."

### 1.3 Prose, Voice, and Readability
- **Register:** British English throughout (including headers, captions, and figures: *standardised*, *normalised*, *behaviour*), APA 7, first-person plural, active voice, and a neutral matter-of-fact tone with no patronising praise (*"deserves credit"*, *"candidly noted"*).
- **Topic sentences and ordering:** Open every paragraph by stating what it establishes. Order Results and Discussion by how much each finding should shift a reader's belief, never by check ID.
- **Concrete prose, zero pipeline jargon:** Keep formal verdict categories (`Robust`, `Qualified`, `Fragile`, `Not supported`, `Indeterminate`, `Untested`) out of running prose — describe what held, what shifted, by how much, and why. Keep internal IDs (`C1`, `T1-01`, `B1`, `X-01`, `F1`, `SC1`) out of section headings and running text (use them in tables and supplement cross-references). Use plain terms (*registered checks*, *pre-registered plan*) rather than pipeline vocabulary (*locked checks*, *anchor*, *Tier 1*, *cells*, *legs*, *delivered-basis*, *runner*, *target table*, *oriented*). For every check or diagnostic introduced, state in plain English **what it tests and why it matters for the substantive conclusion**. Keep raw study paths, variable codes, and code-font formatting off ordinary numbers in main prose.
- **Readability without mechanical quotas:** Avoid wall-of-numbers paragraphs (move multi-statistic comparisons into tables), near-duplicate sentences across sections, stacked multi-clause qualifier chains, and unmotivated bullet lists in narrative Results/Discussion (compact tables or short structured lists in Methods for sample flows or decision rules are fine when they clarify recurring concepts). Treat soft word/phrase advisories from `scripts/audit_prose.py` as editing prompts to judge in context, not rigid word bans.
- **Canonical home:** State each substantive fact, qualification, and credit **once at its canonical home** (where its result belongs) rather than repeating disclaimers across four sections. Abstract and exhibits stand alone, so they carry brief plain pointers rather than pasted copies of technical caveats.
- **Dynamic binding:** Every empirical number, fit status, and label comes from saved results through the report helpers, never hand-typed and never regex-scraped from free-text prose fields.

---

## 2. Semantic Integrity, Placement, Exhibits, and Supplement Standards

### 2.1 Semantic Integrity Over Numbers
1. **Common-unit comparability:** Never subtract, divide, or compute attenuation or retention across incompatible units, samples, or specifications. When a correction fixes broken standardisation or unit mismatches, state the defective original estimate together with its unit defect and interpret only the corrected scale.
2. **Reference provenance and paired eligibility:** Where multiple legitimate bases exist for one model (printed value, released-script rerun, registered reference refit, corrected fit, independent recode), define the naming convention once, keep the basis label attached across every revision, and attribute a shift to a change **only** when a valid, eligible paired comparison isolates that change.
3. **Construct, referent, and actor precision:** Check every subject, verb, and object against the exact measured item, model term, and source document. Distinguish perceived group treatment from personal feeling; distinguish a main effect from an interaction or order contrast; distinguish the original authors, the published article, the released script, and the reproduction runner. Use one consistent sign convention across abstract, prose, tables, and figures.
4. **Non-independent corroboration:** Whenever a secondary or corroborating outcome comes from the same participants or study as a headline finding, disclose the shared sample and inter-outcome correlation rather than presenting it as independent replication.
5. **Yardsticks, decision rules, and Bayes-factor clarity:** Define every decision-bearing threshold, equivalence margin, or convergence rule once *before* the first result that invokes it — stating what it is, who set it and for what purpose, and what triggers pass or fail — and keep its name faithful to its provenance (e.g., never call a design-sensitivity bound an author-chosen smallest effect size of interest). Report the plain directional estimate and interval before comparing it to the yardstick, and disclose when a nearby tested threshold flips the substantive readout. Keep Bayes-factor direction (`BF₀₁` vs. `BF₁₀`), numerator hypothesis (two-sided vs. directional), and posterior direction explicit; compute reciprocals before rounding and link reciprocal displays cleanly. Keep same-sample benchmarks descriptive unless joint uncertainty is modelled.
6. **Numerical agreement vs. diagnostic eligibility in reproduction reporting:** Lead Computational Reproduction with focal-claim reproducibility rather than an aggregate count dump. Report **numerical agreement** (printed-precision matches and rounding/MCSE-tolerance matches) separately from **diagnostic eligibility** (state the exact convergence rule, the size of observed failures such as divergence counts and R-hat, and how many flagged values still match numerically). Never describe MCSE-toleranced matches as *"exactly as printed"*. Keep pipeline-internal bookkeeping mismatches (such as target-table metadata mismatches) out of headline non-reproduction counts and document them in Supplement B. Report separately: (a) runtime/dependency bit-rot or cross-language translation mappings, (b) third-party software bugs (explaining any high-consequence bug mechanism once clearly before citing bug-fixed results, with verifiable upstream status logged in `review/reference_check.json`), and (c) substantive author-code correctness. When `reproduction_scope` is partial or `anchor_mode` is translated, state that plainly up front without claiming native execution or complete coverage.
7. **Omission/error evidence, post-registration provenance, and dated lifecycle boundaries:**
   - Any claim that the original authors omitted or miscoded something must state what they wrote (with structural locator; note manuscript-vs-journal pagination once if they differ), the omitted statistic, and its substantive consequence.
   - Any number computed after registration — including during Step 4B audit — must be labelled retrospective in the sentence reporting it, logged in Supplement D, reconciled against "not run" tables, and stored as a typed JSON field (never regex-parsed from prose).
   - Close small, self-contained analytical gaps via Step 4A → 4B rather than caveating around them.
   - Maintain crisp lifecycle boundaries: distinguish planned remit from observed access (never compress away a documented blinding/access breach), assigned from completed roles, automated checks from pending human sign-off, and full recomputation from compare-only re-comparison under updated tolerances. Verify every quantitative set statement (*"only"*, *"all"*, *"harmless"*, counts, ranges) against its exact membership and strongest contrary case.

### 2.2 Main-Text Placement, Optional Claim Table, and Exhibits
- **Target length:** Roughly **3,500–4,800 rendered main-text words including tables** (excluding Statements and References). This is a pipeline pacing target, not a journal cap.
- **Methods and Results structure:** Include a compact Table 1 of registered checks and their plain-English justification in Methods, plus an upfront bridge for recurring sample sizes, baselines, and yardsticks so later sections do not re-explain them. Open Results with the headline figure (drawn from saved results in one sign convention, enlarged and legible) and plain-language findings ordered by consequence. When a headline result is pooled across studies, provide a per-study visual display (in the main text or Supplement C).
- **Optional main-text claim summary table:** Formal verdict categories remain excluded from running prose, and the full mechanical scorecard lives in Supplement Section A. **Where genuinely helpful** — for example, in multi-claim papers with heterogeneous outcomes where a single claim-to-finding map prevents confusion — the manuscript *may* include one compact claim-by-claim summary table in Results pairing plain-English claims, original vs. revised empirical findings, and formal rating labels defined concisely in the table note. Do **not** include a formal verdict scorecard in the main text by default when the study has one or two straightforward claims.
- **Cover-the-prose exhibit test & APA 7 formatting:** Every table and figure must be numbered, carry an APA 7 short title above the exhibit (bold label on line 1, italicised short title ≤ 65 words on line 2) and a concise `*Note.*` block beneath it, and pass the **cover-the-prose test**: hiding surrounding text, a reader must reconstruct direction, referent, population, group-count order, units, interval family, decision rule, and source key for every distinct row class and exception. Use one quantity type per column, mutually exclusive role labels, and visible differences or decision shifts in comparison rows. Remove stale unreferenced figure files from `manuscript/figures/`.
- **AI Authorship and Social Impact:** Introduce AI authorship plainly in Methods on first mention and keep the main-text AI Authorship & CRediT statement brief (2–3 sentences referring to Supplement Section F). In **Social Impact and Responsibility**, reflect concisely on (1) the specific real-world misreadings or decisions invited by *this reproduction's own headline* and (2) the social impact and limits of AI-authored reproductions themselves, without re-narrating Results.

### 2.3 Reader-Facing Supplement (Sections A–F)
Cite every supplement section from the main text and apply reader-facing layout standards:
- Use distinct `Table S1` / `Figure S1` numbering and `S1`–`S...` pagination.
- Set wide multi-column specification, concordance, and result tables in landscape so columns stay legible and page count stays compact.
- Keep `snake_case` field names out of rendered tables, bold phrases out of running supplement paragraphs, blank threshold cells out of rule descriptions, and stale workflow statuses (*"Assigned"*, *"pending"* outside human sign-off) out of final tables.
- Keep frozen registered wording cleanly labelled (or housed in one dedicated section / linked registration tag) rather than wrapping prose into narrow 4-word columns; use keyed notes for repeated failure statuses; distinguish failed from infeasible comparisons in *"withstood k of n"* summaries; keep multi-page raw package lockfiles in the repository with a pointer; and verify that every exhibit promised in prose actually contains the promised rows.

---

## 3. Step 6 Sequential Workflow and General HARD Defect Families

Step 6 runs in six focused stages so structural cleanup precedes accuracy verification and informed editorial polish never reintroduces fixed errors:

1. **6A — First Editorial & Structural Pass (Neon):** Developmental and structural edit of the Step 5 draft *before* accuracy audit — sharpening the title and Style D abstract, front-loading baselines/yardsticks/sample flows, separating numerical agreement from diagnostic eligibility, organising exhibits and landscape supplement layout, and reviewing `audit_prose.py` soft advisories (stock words, pipeline jargon, dense paragraphs, near-duplicates, uncaptioned tables, stale figures). Saves a concise edit log (`review/editorial/stage1_editorial.md`).
2. **6B — Independent Accuracy & Spine Audit (Astra):** Cold-reads `abstract.txt` first, then audits 6A's rendered PDFs and snapshots against saved results, `intake/paper.pdf`, the registered plan, and `step4_code_audit.md` (`review/editorial/round1_review.md`). Problem-focused and non-prescriptive; names **one canonical location** per finding. Quotations verified by `review_text.py verify`.
3. **6C — Canonical-Location Accuracy Revision (Neon):** Resolves every `HARD` and adopted `SOFT` finding from 6B **at its canonical home** (length-neutral unless fixing an omission; never scattering duplicate caveats across sections or overloading the Abstract/Methods). Writes `review/editorial/round1_disposition.md` ending with a numbered **Protected Distinctions** list (`#1`–`#k`) that anchors each distinction to its canonical home.
4. **6D — Two-Phase Informed Editorial Review (Fable):**
   - *Phase 1 (cold readability & abstract pass):* Reads 6C's rendered PDFs (rasterised in `/tmp`) cold first for title sharpness, plain-English Style D abstract scannability, procedural clutter in Methods, pacing, exhibit visual polish, and supplement usability.
   - *Phase 2 (protected-distinctions alignment):* Opens `round1_review.md` and `round1_disposition.md` (Protected Distinctions) so every recommended cut or rewrite annotates which Protected Distinctions `#k` must stay intact at their canonical homes — and flags any distinction that 6C blurred or stuffed into the Abstract/Methods. Writes `review/editorial/round2_editorial.md`, verified by `review_text.py verify`.
5. **6E — Final Polish & Release Package (Neon):** Applies 6D's editorial polish holistically while preserving all Protected Distinctions at their canonical homes (logging a **Protected Distinctions Audit Table** in `review/editorial/round2_disposition.md`), keeping the Abstract genuinely Style D, visually verifying every PDF page, and completing the release package (`README.md`, `Makefile`, `codecheck.yml`, `replay.json`, `SIGNOFF.md`, `submission/r2_checklist_and_badges.md`).
6. **6F — Fast Diff-Scoped Final Gate (Fable):** Audits ONLY the `6C → 6E` manuscript/supplement diff, the Protected Distinctions list and audit table, `results/prose_audit.json`, and visual sanity of changed PDF pages (`review/editorial/final_gate.md`: `GATE: PASS` or `GATE: MICRO-FIX (<n> items)`). Triggers at most one targeted 6E micro-fix verified by diff only.

**Problem-focused reviews:** Reviewers in 6B and 6D diagnose the exact defect, evidence, and scientific or editorial goal rather than scripting rigid sentence-level patches; supply exact wording only where a number, formula, technical definition, or citation is wrong. A finding requiring new analysis goes back to Step 4A → 4B. Only a dispute over a focal conclusion goes to a fresh Opus delegate to apply the registered rule text.

### General HARD Defect Families
A finding is **HARD** if leaving it unfixed causes a reader to hold a false belief, miss a consequential result, or struggle through broken exhibits or pipeline jargon:
- **Semantic & numerical integrity (6B):** wrong number, sign, unit, or label; arithmetic across unlike units; mislabelled baseline or ineligible pre/post attribution; wrong construct referent or actor; undisclosed non-independent corroboration; mislabelled yardstick, undefined decision/convergence rule, or confused Bayes-factor direction; conflating numerical agreement with diagnostic/convergence flags or calling MCSE-toleranced matches *"exactly as printed"*; unsupported omission/error claim; unlabelled retrospective computation or regex-scraped prose value; over-claiming (including reading an uncertain interval as absence) or under-claiming relative to registered rules; misrepresented partial scope, translation mode, blinding breach, or pending human sign-off; missing required statements or unverified citations.
- **Editorial, structural & exhibit integrity (6D):** non-declarative or contribution-inaccurate title; dense/unscannable or over-long abstract that drops the Style D argument, hides a coding error's consequence, or stuffs in protected caveats belonging in body sections; procedural bloat in Methods or repeated multi-section narration; formal verdict category words used loosely in running prose, internal IDs in headings/prose, or unexplained pipeline jargon; checks reported without stating why they matter; exhibits failing the cover-the-prose test, unnumbered/uncaptioned tables, clipped/illegible figures, stale unreferenced figure files, or unreadable narrow portrait supplement tables; Social Impact failing to address both this headline's real-world use and AI-reproduction risks.
- **Diff-gate regressions (6F):** any dropped, inverted, or misplaced Protected Distinction; newly introduced syntax, modifier, number, or exhibit regression from 6E; or unresolved visual clipping on changed pages.

Everything else is **SOFT**.

---

## 4. Checklist

### Automated (`scripts/verify_render.py`, `scripts/audit_prose.py`)
`results/prose_audit.json` covers **mechanical checks only**; zero mechanical findings never certifies semantic accuracy, unit comparability, baseline provenance, or construct referents.

| ID | Hard | Criterion |
|---|---|---|
| A1 | Yes | No hand-typed empirical digits in prose (`<!-- allow-num: ... -->` for design constants); soft guard against regex-scraping numeric values from prose fields in report helpers/chunks |
| A2 | Yes | Every quoted original value resolves in `intake/original_values.yaml` |
| A3 | Yes | All six outputs render (including `manuscript_with_supplement.pdf`) with pinned library, zero evaluation leaks, unresolved citations/cross-references, or PDF prime-apostrophe defects (`\d′s`), and matching HTML/DOCX numbers |
| A4 | Yes | Formal labels in tables and prose match `results/verdicts.json` |
| A11 | Yes | Required statements present, `[[HUMAN SIGN-OFF: ...]]` kept for author-only attestations, no other placeholder left |
| A5, A9, A10 | No (advisory) | Stock-word and pipeline-jargon advisories for editorial passes; rendered abstract length (140–230 words) and main-text length (3,500–4,800 including tables); caption length (≤ 65 words); exact and near-duplicate sentences; locally dense numeric paragraphs; uncaptioned/unnumbered tables; supplement HTML health (`snake_case` in tables, bold in prose, blank thresholds, stale `Assigned` status, doubled full stops); stale unreferenced files in `manuscript/figures/`; UK/US spelling, raw paths, code-font numbers, verdict category words in main prose, and ID density |

### Judged
| ID | Owner | Hard | Criterion |
|---|---|---|---|
| M1 | 6B (Astra) | Yes | Each focal claim gets its strongest supported sentence, with population/design scope, credit to what original authors printed, and live uncertainty |
| M2 | 6B (Astra) | Yes | Common-unit comparability; explicit baseline provenance and paired eligibility; numerical agreement separated from diagnostic eligibility; MCSE tolerance never called *"exactly as printed"* |
| M3 | 6B (Astra) | Yes | Construct, referent, and actor precision; non-independent corroboration disclosed; no invented caveats after a claim that held |
| M4 | 6B (Astra) | Yes | Yardsticks, decision rules, convergence gates, and Bayes-factor directions defined accurately before first use; supplement supplies exact operational details and matches promised row coverage |
| M5 | 6B (Astra) | Yes | Fair attribution to exact original sections/pagination; omission/error claims carry locator, omitted statistic, and consequence; shared choices counted once; neutral tone |
| M6 | 6B (Astra) | Yes | Post-registration and audit computations labelled retrospective in the reporting sentence, logged in Supplement D, reconciled against "not run" tables, and never altering registered labels |
| M7 | 6B (Astra) | Yes | Methods prose matches the registered plan and design; dated lifecycle boundaries distinguish planned remit vs. observed access, assigned vs. completed roles, pending sign-off, and replay scope |
| M8 | 6B (Astra) | Yes | Abstract stands alone (comparison, reproduction + coding-error impact, core update, live uncertainty); every reference verified in `review/reference_check.json` |
| M9 | 6A / 6D (Neon / Fable) | Yes | Declarative contribution-accurate title; crisp Style D abstract (~160–210 rendered words) free of stacked caveats; clean narrative pacing without procedural front-loading or multi-section repetition |
| M10 | 6D (Fable) | Yes | Concrete empirical prose (no loose verdict-category words, internal IDs in headings/prose, or unexplained pipeline jargon); every check explained in plain English |
| M11 | 6D (Fable) | Yes | Exhibits pass the cover-the-prose test with APA 7 numbering/titles/notes, crisp visuals, optional compact main-text claim table only where helpful, and readable landscape supplement tables |
| M12 | 6D (Fable) | Yes | Social Impact confronts both this headline's real-world use and AI-reproduction risks; AI authorship and CRediT brief in main text and complete in Supplement F |
| M13 | 4B (Neon) | Yes | Executed specifications match the registered plan; shared assumptions, sample changes, and cross-check failure modes recorded |
| M14 | 6F (Fable) | Yes | Diff-scoped final gate: every Protected Distinction preserved at its canonical home; zero regressions or visual clipping introduced by 6E |
