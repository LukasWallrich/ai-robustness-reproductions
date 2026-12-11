# Round 2 informed editorial review (Stage 3A)

Scope: the accuracy-revised renders `manuscript.pdf` (11 pp.), `supplement.pdf` (29 pp.) and `manuscript_with_supplement.pdf` (40 pp.), read against `round1_review.md`, the 18 Protected Distinctions in `round1_disposition.md` §2 (cited below as `#1`–`#18`), `results/prose_audit.json`, `results/verdicts.json` and the three text snapshots. All 11 main pages and supplement pages S1, S2, S6, S10–S13 and S20–S28 were rasterised and inspected; the temporary images have been deleted. Nothing outside `review/editorial/round2_editorial.md` was written.

## 1. Overall assessment

The draft is accurate and within length (4,589 rendered main words, mean sentence 22.4 words, no em dashes), and its Results are ordered by how much each result should change belief. Stage 3B therefore has a density problem, not a length problem. Stage 2B's corrections were mostly added as extra clauses, parentheticals and Bayes-factor lists, so several passages now read as an audit trail: the abstract (236 rendered words), the decision-rules paragraph in Section 2, the seed-handling sentence in Section 3, the opening of Section 4.2 and the Figure 1 note. Twenty-one main-text sentences run to 38 words or more.

Four of the 18 Protected Distinctions are blurred somewhere in the current renders (`#6`, `#9`, `#14`, and `#4`/`#5`/`#7` in stored supplement wording); findings S11–S14 cover them. The remaining distinctions are intact, and each finding below names the ones its fix must leave intact.

**Decisions to review**

1. **Reproduction counts leave the abstract (S01).** The rubric keeps reproduction counts out of the abstract; the current abstract gives two. I recommend one count-free clause. This changes what an abstract-only reader learns about reproducibility.
2. **Trimming Section 2 requires a supplement addition first (S05).** The registered fallback sequence (`#16`) is described in full only in main Section 2. Supplement A names only the high-precision refit, and warp-3 appears only in Table S14. The sequence must be written into Supplement A before the main text is shortened.
3. **Stored registered wording is corrected by notes, not rewording (S14).** Tables S2–S4 reproduce registered text that conflicts with `#4`, `#7` and `#9`. I treat that text as a verbatim record and ask for labelling and notes.

**Checks that passed and need no change**

- Sign convention: positive denotes more anticipated threat in the abstract, Section 4.1, Figure 1 and Table 2; survey trends and White inclusion use natural signs in the main text; the two reversals in Table S9 are declared in its note. The two Study 6 contrast orders are stated explicitly in Section 4.4 (`#10`); keep that wording.
- Headline numbers agree across the abstract, Section 4.1, Table 2, Figure 1, Table S9 and Table S10 (bias 0.17 [0.06, 0.27]; belonging 0.20 [0.09, 0.30]; identity concerns 0.34 [0.15, 0.54]; ideology 3,987 to 2.26).
- All six formal ratings in Table 2 and Table S2 match `results/verdicts.json`. No formal rating word is used as an ordinary adjective in main prose.
- Every supplement section (A–F) is cited from the main text. British spelling is consistent outside reference titles.
- The merged PDF is the 11 main pages followed by the 29 supplement pages with correct orientation changes and no prime-apostrophe defect.

## 2. Findings

Findings diagnose the defect and the goal. Replacement wording is given only where a symbol, citation or format is wrong.

### S01 · HARD · `manuscript.pdf` p. 1, Abstract

The abstract is 236 rendered words against a target of about 165–205, and it reads as a ledger. It opens with a citation and a two-number sample parenthetical, gives two reproduction counts that the rubric keeps out of abstracts, and names all three script errors in brackets. It never says what we did: pre-registration, the independent recode and the nine registered checks are absent. "Instead" follows a sentence about script errors and has nothing to contrast with. "Failing equivalence for belonging and weakening it for bias" reports a label mechanic on two near-identical intervals and invites the reader to see a substantive difference between them. "Because the policy bias contrast grew with conservatism" reads as temporal and causal. The takeaway arrives last. Bias precedes belonging here, while Section 4.1 and Table 2 put belonging first.

Goal: a concept-first abstract. I read "concept-first" as opening with the question and the consequential finding, then what was tested and done, then what held and what stays open. A workable order is: the original null-threat claim and comparison (one sentence); what we did (one sentence); the two pooled estimates with intervals and what the intervals do and do not show; the Study 4 identity-concerns contrast and the ideology result; what held; what is unresolved and why; one count-free clause on computational reproduction.

Protected Distinctions to keep intact while cutting:
- `#1`: if only one sample size stays, it is n = 1,354 attached to the pooled threat estimates. Never attach 1,998 to the experiments or to the estimates.
- `#2`: say that both intervals exclude zero and include the 0.179 SD margin, so neither absence nor an effect beyond the margin is shown. The label split can leave the abstract; it stays in Section 4.1 and Table 2.
- `#6`: state loss of strong null support and a larger bias contrast at higher measured conservatism, with no causal verb and no claim about the other three indicators.
- `#8`: keep "previously unreported contrast" and "same-sample" (or "same respondents").
- `#10`, `#11`: keep "exclusive versus standard" for Study 6 and "registered pooled" for the unresolved comparisons.
- `#14`: the divergence flags may be dropped but must not be called minor.
- `#17`: if the script errors are mentioned, the all-inclusive revision stays limited to single-study supplemental contrasts.

- Verbatim quote: "Instead, rescaled multicultural-minus-colourblind shifts persist for bias expectations (0.17, 95% CI [0.06, 0.27] SD) and reduced belonging (0.20, 95% CI [0.09, 0.30] SD); both intervals exclude zero and cross the 0.179 SD design-sensitivity margin, failing equivalence for belonging and weakening it for bias."

### S02 · HARD · `manuscript.pdf` p. 5, Section 4.1 heading

"Contradict" is stronger than the title's "Challenge" and stronger than the section's own evidence. In the same section the omnibus null Bayes factor rises from 104.31 to 247.92 under random slopes, the calibrated pooled prior still gives 8.96 in favour of the null, and the pooled all-positive test gives BF₁₀ = 1.52. Neither interval lies beyond the margin (`#2`), and the identity-concerns contrast has no vote in the formal rating (`#8`), yet the heading enlists it. A reader who skims headings will take away a refuted null. Goal: a heading that states what the section shows, namely that absence of threat is not established for belonging and bias, at the same strength as the title. Keep `#2`, `#7` and `#8`.

- Verbatim quote: "4.1 Equivalence Testing, Prior Calibration, and Identity Concerns Contradict the Null-Threat Conclusion"

### S03 · SOFT · `manuscript.pdf` p. 1, title

The title is 18 words, leads with two methods and stacks nouns ("Null Threat Claims"). "Vignettes" leaves out the survey study and the article type, and "Moderation Reanalyses" promises more than the ideology result delivers, since the null is still weakly favoured at 2.26 (`#6`). Goal: a shorter title that names the finding or the question first and identifies the paper as a robustness reproduction of Ballinger and Crocker (2021). "Challenge" is licensed by the evidence; anything stronger is not (`#2`).

- Verbatim quote: "Equivalence and Moderation Reanalyses Challenge Null Threat Claims for White Respondents in Ballinger and Crocker’s (2021) Vignettes"

### S04 · HARD · `manuscript.pdf` pp. 2–7, pipeline vocabulary in main prose

Internal vocabulary leaks throughout the main text. The rubric bans "oriented", which appears twice in Section 2 ("oriented in the threat direction", "oriented positively"). Other instances: "Tier 1 contamination" and "post-lock scope qualifications" (Section 2); "comparator-labelled", "intake label mismatch", "native runner", "overflowing anchor seeds", "prior-calibration cells" (Section 3); "deciding comparisons" and "auxiliary grids" (Section 4 opening); "delivered-unit reference", "paired rescaling check is ineligible" (Section 4.2); "the rescaling cell is infeasible and the clean REML fallback lacks an eligible Bayesian benchmark" and the quoted clause below (Section 4.3); "pooled rescaling cells" (Section 4.4); "failed zero-divergence convergence" three times. A reader outside the pipeline cannot parse these. Goal: say what each term means in plain words, once, and use ordinary nouns afterwards ("the registered plan", "the scripts as released", "did not converge").

Protected Distinctions that the plain wording must still carry:
- `#4`: the delivered pooled valuing slope mixes raw Study 4 units with standardised studies, so no SD difference or retained percentage links it to the corrected slope. The clause about the mechanically executed half-reference threshold already sits in the Table S9 note and can leave the main text.
- `#11`: native runs passed sampler checks; the registered pooled Bayesian comparisons did not; the REML estimate of 0.26 SD exists but supports no inference about a rescaling shift.
- `#13`: replacing "Tier 1" with "the registered plan" must not drop the disclosure of the verification session, the 95 and 6 counts or the quarantine.
- `#18`: Table S9 holds the 55 comparisons that determined the formal ratings; other quoted sensitivity values are in the archived result files.

- Verbatim quote: "the locked half-reference check ran mechanically on that raw-and-SD anchor"

### S05 · HARD · `manuscript.pdf` pp. 2–3, Section 2 final paragraph

This paragraph is about 270 words of protocol machinery in the main text: R-hat, effective sample size and bridge-spread thresholds, `adapt_delta`, `max_treedepth`, warp-3 repetitions, then five Bayes factors listed before the reader knows why they matter. The rubric asks for no protocol machinery in the main text. Goal: keep the four decision yardsticks that a reader needs to interpret Results (the Bayes-factor thresholds, the 0.179 SD margin and its origin, the directional rule, and the fact that non-converged fits are not interpreted) and move sampler settings and the fallback sequence to the supplement.

Two constraints from the Protected Distinctions:
- `#16`: the full fallback sequence currently exists only in this paragraph. Supplement A names only the high-precision refit, and warp-3 appears only in Table S14. Add the sequence to Supplement A or C first. The main-text summary must still distinguish sampler failures from bridge-spread failures and must not return to "any failure triggers one refit". The 0.174 log-unit agreement stays scoped to the eligible prior-calibration comparisons.
- `#5`: the four pooled threat Bayes factors (79.27, 80.08, 87.53, 104.31; recode 101.98) must each stay attached to its named basis, with the statement that the gaps are not attributed to one cause. A four-row inline table or a Table 2 note would carry them more legibly than a sentence, and Section 4.4 is where the reader needs them.

- Verbatim quote: "We define all decision yardsticks, convergence rules, and statistical baselines once."

### S06 · HARD · `manuscript.pdf` p. 4, Section 3 final sentence

A 47-word sentence describes runner internals (expression dispatch, effective chain seeds, 32-bit overflow, bridge seeds, a fixed replacement seed). Supplement B already carries the runner description and Supplement C the seed replacement. Goal: the main text states the three things the rubric asks for (the scripts ran with only local path changes, no third-party software bug was found, and whether the authors' code implemented their stated methods) and points to Supplement B–C for seed handling. Under `#14`, any shortened wording must not say the native rerun replaced seeds, and under `#5` it must not attribute printed-to-refit gaps to seed overflow alone.

- Verbatim quote: "The native runner dispatched target expressions, retained supplied Stan seeds while logging RStan effective chain seeds (which can fall back on 32-bit overflow), and supplied separate R and bridge seeds, whereas replacing overflowing anchor seeds with fixed seed 20261209 is a registered reference-refit rule"

### S07 · SOFT · `manuscript.pdf` p. 4, Section 3 third paragraph

The paragraph announces three coding errors and then enumerates "First" to "Fourth". The fourth item is the set of reporting mismatches, but it reads as a fourth error and conflicts with the abstract's count of three. The same paragraph also forward-references Section 4.3 and states the rescaling effect on Bayes factors that Sections 2 and 4.4 repeat. Goal: separate the three errors from the reporting mismatches structurally, and state the Bayes-factor consequence once (Section 4.4).

- Verbatim quote: "Auditing the R scripts against the Methods uncovered three verifiable coding errors and a set of reporting mismatches."

### S08 · HARD · `manuscript.pdf` pp. 5–6, Section 4.1 third paragraph

The topic sentence promises two checks that explain why the omnibus Bayes factor favoured the null. The second item is the Study 4 identity-concerns contrast, which explains nothing about the omnibus Bayes factor. It is the abstract's third headline result, and here it is buried as "Second" in a paragraph of about 230 words and some 20 numbers. Within the prior-calibration half, the reader must switch between BF₀₁ values below 1 and BF₁₀ values above 1 without help, and "0.524 matches the benchmark (d = 0.43, SD = 0.30)" leaves the derivation unexplained (Supplement C gives it as a root sum of squares).

Goal: two paragraphs, each opening with what it establishes. The identity-concerns paragraph must keep all four limits in `#8`: the scale and its correlations were reported and only the policy contrast was not; same respondents and not independent; outside the formal rating; interval extending slightly below Study 4's 0.161 SD margin. The prior paragraph must keep `#7`: the unit-normal prior is an equally defensible choice and not an error; the 0.25 prior tests an unrestricted alternative of any sign; only the 0.524 all-positive test addresses the threat direction.

- Verbatim quote: "Two further checks clarify why the omnibus Bayes factor favoured the null."

### S09 · HARD · `manuscript.pdf` pp. 6–7, Section 4.2 first paragraph

The result (strong null support falling from 3,987 to 2.26) arrives in the fifth sentence, after five other Bayes factors (1,872.98, 1771.71, 3809.16, 3,987, 307.81) and two sentences of eligibility bookkeeping. "An equally defensible equal-weight mixture" doubles "equal", "joint rescaled" is undefined, and the three component values "0.050 to 0.067" carry no BF label or direction. A later 43-word sentence holds three numeric parentheticals. Goal: result first, then what the original already printed, then one plain sentence on why the released-units comparison cannot show what rescaling changed. The native and recode Bayes factors are in Table S8 and can be cited there.

Keep under `#6`: Table 10's printed interaction (.12 [.05, .19]) and BF₀₁ = 1,872.98; the 3,987 fit as the reference; 2.26 as weakly favouring the null while no longer strong; no causal verb; no equivalence claim for the other three indicators. Keep under `#5`: the Study 4 status-threat values 850.40, 633.79 and 5.64 with their bases. Keep under `#7`: the mixture described as equally defensible.

- Verbatim quote: "Because its delivered-unit reference failed convergence, the paired rescaling check is ineligible and cannot isolate rescaling’s historical shift."

### S10 · HARD · `manuscript.pdf` p. 6 (Table 2), p. 7 (Section 4.3 heading), p. 9 (Discussion)

Table 2's formal ratings are not glossed in the main text and appear to contradict the prose. The Section 4.3 heading says valuing of diversity "Holds Clearly" while the valuing row reads "Indeterminate". The Discussion says findings "held up cleanly" while the survey row reads "Qualified" and the Study 6 row "Untested", and the same Discussion sentence carries a parenthetical caveat that undoes "cleanly". The note under Table 2 names a six-tier classification without saying what any tier means. Goal: a one-clause gloss for each of the four labels shown, a statement of why the valuing rating is driven by its minority-valuing half (`#11`) and why Study 6 has no same-estimand check (`#10`), and prose verbs that match ("cleanly" goes). The ratings themselves must not change.

- Verbatim quote: "At the same time, major empirical findings held up cleanly."

### S11 · HARD · `manuscript.pdf` p. 6, Table 2 cells; `supplement.pdf` p. S10, Table S5 row B12

Protected Distinction `#9` is contradicted in two exhibits. Section 4.5 says the retrospective joint test shows trajectory variation "without quantifying divergence size", yet Table 2 summarises it as "retrospective partisan divergence" and Table S5 as "highly significant partisan moderation of the support trend". Goal: both cells use the Section 4.5 description.

Other Table 2 cells are telegraphic to the point of ambiguity. "Weakens it" has no clear referent (the rule cannot be weakened); the pairs "8.09 and 11.26" and "[−0.35, 0.19], [−0.29, 0.33]" do not say which is White inclusion and which is White valuing; the "Original headline basis" cell for Study 6 contains a registered refit value; "Study 4 concerns 0.34 SD" sits in the threat row with no marker that it is outside the rating (`#8`). Goal: each cell readable without the prose, with `#2` (the mean-threshold explanation stays in Section 4.1), `#5` (printed versus registered values named) and `#8` intact.

- Verbatim quote: "Holds with wave-aware CIs ([0.008, 0.044]; [−0.023, −0.003]); unweighted extract; retrospective partisan divergence"

### S12 · HARD · `manuscript.pdf` p. 9, Section 5.1 first paragraph

This sentence extends the ideology result to belonging. Under `#6` only the bias-expectations contrast was larger at higher measured conservatism; the belonging component favoured omitting the interaction (BF₁₀ = 0.060 in Supplement C). The sentence then prescribes a remedy ("clearer communication and monitoring") that no analysis here tested. Goal: limit the conservatism statement to bias expectations, without causal wording, and either drop the remedy or mark it as untested.

- Verbatim quote: "especially around anticipated bias and belonging among politically conservative respondents"

### S13 · HARD · `supplement.pdf` p. S21, Section C; `manuscript.pdf` p. 9, Discussion third paragraph

Section 3 says funnel geometry is a known trigger of divergences whose "exact causal share was not isolated experimentally" (`#14`). Supplement C then says the 19 comparisons failed "solely due to" divergences "induced by Neal's funnel geometry", and the Discussion says retaining the wide prior "inherited the funnel geometry that left registered pooled comparisons … unresolved". The supplement and Discussion assert the mechanism that Section 3 declines to assert. Goal: one consistent, qualified attribution in all three places.

- Verbatim quote: "induced by Neal’s funnel geometry (Neal, 2003)"

### S14 · HARD · `supplement.pdf` pp. S1–S6, Supplement A prose and Tables S2–S4

Stored registered wording in the supplement contradicts distinctions that Stage 2B fixed in the main text:
- `#7`: "penalises the alternative four-fold" appears five times and "penalised as if it had to appear on four" twice (Tables S2 and S4), against main Table 1's corrected description.
- `#4`: "raw 1-7 units" appears six times, against the corrected "shifted raw composite units".
- `#9`: Table S3 repeats "lose a job or promotion" with no note. Table S2 has a note for this; Table S3 does not.
- `#5`: Supplement A calls the reference the "original-code rerun" and measures against "the original-code interval width", and Section C refers to a "benchmark original-code fit". This is the conflation of native rerun and registered refit that Table S9 now avoids with "Reference fit".

Goal: readers can tell verbatim registered text from the paper's current description. If the stored text is a registration record, label those columns as registered wording and extend the notes under Tables S2–S4 to give the main-text reading for each point; the Supplement A prose is ours and can simply use the Table S9 term.

- Verbatim quote: "so a four-indicator BF01 penalises the alternative four-fold and can favour the null while indicators credibly move"

### S15 · HARD · `manuscript.pdf` p. 5, Figure 1 note and plot

The note is 104 words against the 65-word cap. It repeats what the legend and the in-plot label already say and adds a remark about what Figure S1 covers. Goal: at most 65 words. Three things must survive (`#18`, `#8`, `#3`): the dashed line is the pooled 0.179 SD margin and Study 4's own margin is 0.161 SD; the square is a single-study contrast on the same Study 4 respondents; the open circles show directions and are not six established effects. The Figure S1 coverage remark can move to the sentence below the figure.

Plot details, all SOFT: the dashed pooled line runs through the identity-concerns row, which invites the comparison the note warns against, so stopping the line at the dotted separator or marking 0.161 in that row would let the plot carry the distinction; the legend says "95% CI" while the note says equal-tailed posterior intervals; the axis label "standardised SD units" is redundant (also on Figure 2); the row label "Lower performance expectations" differs from the text's "expected group performance".

- Verbatim quote: "Positive values denote greater anticipated threat under multicultural relative to colourblind statements on the Study 4 rescaled basis."

### S16 · HARD · `supplement.pdf` pp. S6–S11 (Table S5), pp. S2–S3 (Table S2), pp. S5–S6 (Table S4)

Table S5 sets seven columns on a portrait page. Its "Basis" column, which holds the longest text, is about ten characters wide, so each justification runs as one to three words per line down two pages; the final third of row B12 stands alone on p. S11 with the rest of the row empty. The table occupies five pages, most of them white. Tables S2 and S4 have the same imbalance on a smaller scale, and Table S2's "What was tested" cell joins up to 150 words with semicolons followed by capital letters. Goal: column widths proportional to content (or landscape), rows that do not break mid-cell where avoidable, and the Table S2 cell split into its three parts (checks withstood, checks not withstood, not testable). The Table S5 note and row B1 content protected by `#4` and `#9` stay as they are.

- Verbatim quote: "Table S5: Positions on Contested Original Choices and Articulated Alternatives"

### S17 · HARD · `supplement.pdf` pp. S13–S20, Table S8

The "Description" column is truncated with ellipses although the table uses roughly two thirds of the landscape width. Adjacent rows become indistinguishable: several end "+ controls: 9…" or "(DISCAFF): 95%…", and Bayes-factor rows end "colourblind vs m…". This is the value-by-value record of the reproduction, and a reader cannot identify a row without the target ID. Goal: full descriptions, using the unused width or wrapping. Lesser points: the ASCII arrow "->" in descriptions, and mixed thousands separators between the "Printed" and recomputed columns (1,998 and 1998).

- Verbatim quote: "Table S8: Value-by-Value Concordance Against Original R Code and Clean-Room Recode"

### S18 · SOFT · `supplement.pdf` pp. S23–S24, Table S9

Three usability problems. First, the comparison names ("meta gdval", "s4 wval", "mod ntb", "mod cow", "mod ethid", "rs") have no key, and the table uses about 60% of the page width, so plain names would fit. Second, the note runs to about 330 words in one paragraph mixing prose and code font. Third, failed comparisons are shown inconsistently: Bayes-factor rows show dashes, while interval rows marked "Infeasible [a]" show estimates from fits that did not converge (for example the pooled minority-valuing row), with nothing to say those numbers are not interpretable. Goal: a readable key (a small key table or a structured list), plain row names, and one consistent treatment of failed comparisons. Every element protected by `#18` stays: all reference-basis codes including `B` and status `[c]`, the sign reversals, the interval families and the rule that separates the belonging and bias labels (`#2`), and the mixed-unit warning for code `M` (`#4`).

- Verbatim quote: "Table S9: Deciding Comparisons, Reference Bases, Decision Thresholds, and Diagnostics Across the Nine Registered Checks"

### S19 · SOFT · page breaks and float placement, `manuscript.pdf` p. 4; `supplement.pdf` pp. S11–S12, S27–S28

- Main p. 4 is about 40% blank because Figure 1 moves to p. 5 with the Results heading.
- Table S6 has four data rows and splits after the first (header and one row on p. S11, three rows on p. S12).
- Table S15 splits across pp. S27–S28, and its "Role" column uses step codes ("2A-design", "3B", "6C") with no key, so the table the main text cites for AI contributions cannot be read on its own.
- Blank lower halves on pp. S12, S20, S22 and S24 follow from the landscape tables and are acceptable.

Goal: keep short tables on one page, key or rename the role codes, and reduce the gap on main p. 4 if the Results-opens-with-Figure-1 layout allows.

- Verbatim quote: "Table S6: Reconciliation of Study 5 and Study 6 Printed Pair Counts Against Scripted and Documented Samples"

### S20 · SOFT · `manuscript.pdf` p. 7, Section 4.3 second paragraph

A nine-word sentence gives a sizeable single-study drop in perceived White inclusion with no interval and no comment, in a paragraph whose conclusion is "unresolved". The saved two-stage output holds this slope's standard error, so an interval is available through the helpers. Goal: report it with its interval and say in a clause what it implies (between-study heterogeneity, already indicated by the reported tau), or remove it. Coverage in `#11` stays: Study 7 is one of the five inclusion studies.

In the same paragraph and the one before: "the abstract's" should read as the original abstract's, since this paper has its own; "(5.17 at 0.524)" and "dropping from 2.54 to 1.45" give Bayes factors with no label or direction; "tau" should be the Greek letter.

- Verbatim quote: "Study 7 showed lower White inclusion at −0.41 SD."

### S21 · SOFT · `manuscript.pdf` pp. 7–8, Section 4.4

The third paragraph opens with a 52-word sentence carrying six Bayes factors and ends with a telegraphic parenthetical that a reader has to decode. Goal: full sentences; the six values could sit in a three-row inline table. Under `#17` the scope must stay exact: the coding error affected only the two Study 6 supplemental contrasts (n = 140 and n = 167) and the Study 6p pilot; pooled all-inclusive coding was already correct; Study 5's 55.54 is a separate prior check.

The first paragraph restates the rescaling effect on the pooled Bayes factor (87.53 to 104.31) that Section 2 lists and Section 3 summarises. State it once, here (`#5`).

- Verbatim quote: "Pooled AIM coding was already correct (p. 80 not overturned, though its pooled prior check failed convergence)"
### S22 · SOFT · `manuscript.pdf` pp. 8–9, Discussion first and second paragraphs

The first paragraph re-reports Section 4.1 nearly sentence for sentence, and the second repeats the list of findings that held from the abstract and the section headings. "The boundary" appears three times in two sentences without being named in this section. Goal: the Discussion interprets. One sentence can recall the pattern, and the space goes to what the component-specific pattern means for the nonzero-sum account. Under `#3` that sentence must still separate unresolved anticipated negative affect (how the respondent expects to feel) from expected group performance, which fits within the margin only under common slopes.

- Verbatim quote: "Anticipated negative affect about working with a coworker stays unresolved across zero and the boundary, and only expected group performance fits within the boundary, solely under common slopes."

### S23 · HARD · `manuscript.pdf` p. 9, Discussion third paragraph

Kruschke (2018) and Lakens et al. (2018) are equivalence-testing references. They are attached to a sentence recommending hierarchical priors, ordinal models and field experiments, none of which they address. A reader would take them as support for that recommendation. Goal: remove the citation from this sentence, or cite sources that make the recommendation after verifying them.

- Verbatim quote: "testing workplace behaviour requires field experiments rather than vignette reanalysis (Kruschke, 2018; Lakens et al., 2018)."

### S24 · SOFT · `manuscript.pdf` p. 9, Section 5.1 second paragraph

The paragraph on AI-authored reproductions is general and could close any paper from this pipeline. The first paragraph is specific and good. Goal: reflect on this reproduction's own risks, which the paper already documents: no human has yet attested oversight (`#18`); a reviewer session read data-side material during planning and was quarantined (`#13`); 19 of 55 registered comparisons are unresolved under our own strict convergence criterion; the original authors' response is not yet recorded. The closing sentence lists "human-oversight disclosures" among things that let readers check the work, while those disclosures are still placeholders. Under `#18` the text must not imply that oversight has occurred.

- Verbatim quote: "Publishing full provenance logs, blinded review audits, and transparent AI-authorship and human-oversight disclosures lets readers inspect and contest every step independently."

### S25 · SOFT · `manuscript.pdf` p. 2, Section 2 second paragraph

Two consecutive ledger sentences (46 and 40 words) list per-study sample flows and then the four pooled totals. The per-study flows would read better as a small table, in the main text or the supplement. Goal: the prose keeps the four pooled totals in one sentence and nothing else. `#1` fixes what that sentence must say: 1,998 combined rows across all arms, 1,974 after race selection, 1,417 in the two focal arms, and 1,354 four-outcome complete cases across six studies. If the per-study flows move, the Transparency Statement's pointer ("Sample sizes appear in Section 2") must move with them. The section title's "Sample Flows" is pipeline wording.

- Verbatim quote: "Sample flows were: Study 2, N = 199; Study 3, 258 total and N = 221 after exclusions; Study 4, N = 393; Study 5, 365 raw, 357 White, and N = 327 filtered; and Study 6, 324 raw, 323 White, and N = 277 filtered."

### S26 · SOFT · `manuscript.pdf` p. 8, Section 4.5 and Figure 2

- The party-by-time sentence reports a "significant" test with no statistic and points to "Supplement Table S5" without naming row B12, where the statistic is. The sentence is 43 words.
- The second survey item has three names: "perceived non-selection harm to Whites" (text), "Perceived harm to Whites" (Figure 2 panel) and "non-selection" (Table 2). `#9` fixes the referent (a White person will not get a job or promotion); "harm to Whites" alone is the least accurate label and is the one on the figure.
- "First, visually," is an awkward opening.
- The citation and "(Table 2)" stand in back-to-back parentheses.

Goal: one label for the item, a locatable pointer, and shorter sentences. `#9` stays whole: the visual description is not a tested trajectory; the omitted linear interaction was also non-significant; the joint test is retrospective, quantifies no divergence size and did not decide the rating.

- Verbatim quote: "A retrospective joint two-degree-of-freedom F-test of both collinear terms in the archived code audit (Supplement Table S5) shows significant trajectory variation without quantifying divergence size or linear slope differences, and did not decide the formal survey-claim rating."

### S27 · SOFT · APA 7 citation form, `manuscript.pdf` throughout; `supplement.pdf` pp. S11, S22

- Narrative citations use an ampersand nine times in the main text, beginning with the first words of the abstract, and again in Supplement B. APA 7 narrative form is "Ballinger and Crocker (2021)"; the ampersand belongs inside parentheses only.
- The Jeffreys citation is a narrative citation nested inside parentheses, and its "p. 30" is a page of the Ballinger and Crocker manuscript, which the construction attributes to Jeffreys.
- Supplement C has the same nesting with "Viechtbauer (2010))".

- Verbatim quote: "The authors inferred null support from null-over-alternative Bayes factors (BF₀₁; Jeffreys (1961), p. 30)"
### S28 · SOFT · numbers, symbols and notation, `manuscript.pdf` pp. 1–8; `supplement.pdf` pp. S11, S21

- Numerals below 10 that are not statistics appear as digits: "9 pre-registered checks", "all 9 checks", "the 4 comparator-labelled", "all 6 data-aware items", "0 zero-inclusion disagreements". APA 7 uses words here; the helpers can emit words.
- Thousands separators are inconsistent within one sentence (quoted below, beside "1,872.98" and "3,987").
- Scientific notation is printed in E-format in prose ("0.01e-5", "8.08e-42", "3.82e-17"), and the supplement prints carets ("±0.5 × 10^−d", "2 × 10^−11"). Typeset these as powers of ten. Under `#14` and `#15` the values and their descriptions stay: the printed and native values remain separate from the three small deviations, and the recode difference stays a maximum of 3.82 × 10⁻¹⁷, never "below".
- "tau" is spelled out twice; "SD" is roman where it is a statistic ("d = 0.43, SD = 0.30"); "small-df" is roman while "df" is italic elsewhere.
- Code font appears on an ordinary interval ("[−0.179, 0.179]") and a formula ("X − mean/sd") in main prose, and three phrases in Sections 2–3 are set in bold mid-sentence. The rubric keeps code font off ordinary numbers in main prose.
- The registration date is in ISO form in running text, and the Study 6 Bayes factor appears as ".010" and "0.010" in one sentence.

- Verbatim quote: "convergence-flagged native 1771.71; recode 3809.16"

### S29 · SOFT · `manuscript.pdf` pp. 1, 10–11, front matter and References

- The PDF title block has no keywords line, although the HTML snapshot has one.
- References are set flush left with paragraph spacing; APA 7 uses a hanging indent.
- "3rd edn" should be "3rd ed." in APA 7.
- Four Journal of Statistical Software entries (Bates et al., Bürkner, Gronau et al., Halekoh and Højsgaard) and Viechtbauer in the supplement end at volume and issue with no page range or article number. Add these from the authoritative record.
- OSF and GSS URLs are in code font while the GitHub release URL and DOIs are in body font.

- Verbatim quote: "Jeffreys, H. (1961). Theory of probability (3rd edn). Oxford University Press."

### S30 · SOFT · `manuscript.pdf` pp. 1–2, page-locator note

The Introduction cites manuscript pages four times (p. 77, p. 47, p. 20, p. 75) before Section 2 explains that locators refer to the accepted-manuscript PDF. The rubric asks for the explanation once, at first use. Goal: move the note to the first locator.

- Verbatim quote: "Page locators refer to PDF pages of the accepted manuscript deposited on OSF (submitted May 2020; published in 2021 in Journal of Personality and Social Psychology), and supplement locators refer to PDF pages of the authors’ online tables."

### S31 · SOFT · `manuscript.pdf` pp. 9–10, Statements

"StaRT" is neither expanded nor cited. "The reproduction ledger" and "the study README" are pointers a reader cannot follow. "Cold replay" is pipeline wording. The registration tag and date are given in full in both Section 2 and the Protocol Registration statement. Goal: expand and cite the reporting guideline (after verifying the reference), name the archived file or repository location, and give the tag once. Under `#1` the Transparency Statement must keep its limited promise: Table S6 reconciles only the four Study 5 and Study 6 arm pairs. Under `#18` and `#13` the pending attestations and the review-access disclosure stay.

- Verbatim quote: "This reproduction follows StaRT reporting guidance."

### S32 · SOFT · `supplement.pdf` pp. S21, S26–S27, supplement prose and naming

- "Zero exceeded the 0.5 log-unit flag" reads as its opposite on first pass; the meaning is that no comparison exceeded it.
- Table S13 uses informal or undefined terms: "is theatre", "no sceptic would credit", "fails the flip test".
- The same quantity is called "Formal rating" (main Table 2), "Verdict" (Table S2) and "Label" (Table S9).
- "Preregistered" (Table S5) and "pre-registered" (elsewhere) are mixed.
- Supplement A's second paragraph is about 250 words of rule definitions in code font; a three-row table of rule families would be easier to use and would hold the `#2` mean-threshold rule and the `#16` fallback sequence (see S05) in one place.

- Verbatim quote: "(zero exceeded the 0.5 log-unit flag)"

### S33 · SOFT · structure and signposting, `manuscript.pdf` pp. 1, 6, 9

- Section 5.1 is the only subsection of the Discussion; APA 7 avoids a single subsection. A top-level section would also give Social Impact and Responsibility more weight.
- Table 2 lists claims in claim-number order (survey first) while Sections 4.1–4.5 run in order of consequence (survey last). Matching the table to the section order would help.
- The Introduction's closing sentence compresses the design into a list ending "separating coding errors, criteria, and sampling limits", which does not tell the reader what the checks ask.
- The main text repeats "0.179" 12 times, three of them in the first paragraph of Section 4.1; after the first definition "the margin" suffices, provided the design-sensitivity origin stays at the definition (`#2`).

- Verbatim quote: "We report a direct R reproduction, a clean-room recode, and 9 pre-registered checks separating coding errors, criteria, and sampling limits."

## 3. Exhibit check

| Exhibit | Self-sufficiency, legibility and layout |
|---|---|
| Figure 1 (main p. 5) | Legible at page size, title above, clear legend. Note is 104 words (S15). Dashed pooled line crosses the Study 4-only row (S15). |
| Figure 2 (main p. 8) | Clean and legible; note is 37 words. Panel title "Perceived harm to Whites" is the least accurate label for the item (S26). Redundant "standardised SD units". |
| Table 1 (main p. 3) | Readable; note is 63 words. Row text is telegraphic in the prior row but interpretable. |
| Table 2 (main p. 6) | Labels not glossed and at odds with prose (S10); ambiguous cells and a `#9` conflict (S11); row order differs from section order (S33). |
| Tables S1, S3 | Clear. Table S3 repeats stored wording without the note Table S2 has (S14). |
| Tables S2, S4, S5 | Column widths badly balanced; Table S5 runs five pages (S16). Stored wording conflicts (S14). |
| Table S6 | Splits after its first row (S19). |
| Table S7 | Clear. |
| Table S8 | Descriptions truncated with unused width (S17). |
| Figure S1 (p. S22) | Legible, sample sizes on the axis. Note is about 80 words, over the cap; the `#18` content (pooled margin; pooled-dataset samples) must stay. |
| Table S9 | Unkeyed row names, 330-word note, inconsistent display of failed comparisons (S18). |
| Table S10 | Clear. "tau" header should be the Greek letter (S28). |
| Tables S11–S14 | Clear layout. Table S13 tone and undefined terms (S32). |
| Table S15 | Splits across pages; role codes unkeyed (S19). |
| Table S16 | Clear three-column layout across pp. S28–S29. |

Navigation from the main text to the supplement works: every section is cited, and Tables S1, S2, S4, S5, S6, S9, S10 and S15 and Figure S1 are cited by number. Two pointers are too coarse to follow: "Supplement Table S5" for the joint test (row B12; S26) and "the reproduction ledger" (S31).

## 4. Protected Distinctions status

| # | Status in the current renders | Findings |
|---|---|---|
| 1 | Intact in the abstract, Section 2 and the Transparency Statement. At risk when the abstract and Section 2 are cut. | S01, S25, S31 |
| 2 | Intact in Section 4.1 and the Table S9 note. Compressed to an ambiguous "weakens it" in the abstract and Table 2. | S01, S11 |
| 3 | Intact in Section 4.1, the Discussion and Figure 1. | S15, S22 |
| 4 | Intact in main prose. Stored "raw 1-7 units" persists in Tables S2 and S4. | S04, S14 |
| 5 | Intact in main prose and Table S9. Supplement A still says "original-code rerun". | S05, S09, S14 |
| 6 | **Blurred** in Section 5.1, which extends the ideology result to belonging. Abstract uses causal "because … grew". | S01, S09, S12 |
| 7 | Intact in main Table 1 and Section 4.1. Stored "four-fold" persists in Tables S2 and S4. | S08, S14 |
| 8 | Intact but buried and mis-framed in Section 4.1; enlisted by the Section 4.1 heading. | S02, S08, S11 |
| 9 | **Blurred** in Table 2 ("partisan divergence") and Table S5 ("highly significant partisan moderation"). Table S3 keeps "lose a job". | S11, S14, S26 |
| 10 | Intact. Both contrast orders are explicit in Section 4.4. | S10 |
| 11 | Intact; expressed in pipeline vocabulary in Section 4.3. | S04, S10, S20 |
| 12 | Intact in Section 4.2 and Supplement C. | none |
| 13 | Intact in Section 2, the AI Authorship statement and Supplement E. | S04, S24 |
| 14 | **Blurred**: Supplement C and the Discussion assert the funnel mechanism that Section 3 qualifies. | S06, S13, S28 |
| 15 | Intact in Section 3 and Supplement D. | S28 |
| 16 | Intact, but stated in full only in main Section 2. | S05, S32 |
| 17 | Intact; telegraphic in Section 4.4. | S01, S21 |
| 18 | Intact. Section 5.1's closing sentence should not imply completed human oversight. | S15, S18, S24 |

STATUS: ok
