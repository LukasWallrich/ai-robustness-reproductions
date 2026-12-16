# 6D accuracy gate · Wald et al. (2024)

## Abstract on first reading

The studies compared women’s and men’s entry into higher office over their careers and their willingness to run for a workplace role after short or long assigned tenure. The focal estimates reproduced. The early gap held up better than the claim that experience closes it. Shorter tenure was linked to a lower chance of choosing to run through lower expectations of success in both groups. The difference between groups remains uncertain, and measuring beliefs cannot establish that they caused the choices. The revised abstract meets §1.2, including the translation caveat, uncertainty under state clustering and the limits of the modelled pathways.

## 6C correction verified

**Introduction, paragraph 2, p. 1, `manuscript/manuscript.qmd:27`.** The only manuscript source change from `c270bcf` to `87aa3ed` was the requested phrase “whether moderation survives simultaneous inference across the two equally preregistered outcomes”. Wald et al. tested both interactions separately (p. 1300, rating *p* = .032 and choice *p* = .064). The sentence now identifies the missing joint check, consistent with §4.4, Table S9 and Claims Ledger entry #4. The sentence remains grammatical and all citations and numeric bindings are unchanged.

The recheck confirms §3 of the editorial polish record. The prose audit passed with the same two density advisories and no hard failures. All six output hashes match the updated render receipt, which reports 364 numeric tokens each in HTML and DOCX. Page 1 rendered identically in the standalone and combined PDFs. The revised paragraph fits without clipping or overlap. Temporary PNGs were removed.

## Claims Ledger and verification

Checked `65a5c4d` → `55c76b2` against the ledger and the 6C verification table. All six main-text invariants and the conditional qualifier survive.

| Entry | Evidence in the rendered package |
|---|---|
| #1 | §3 and Supplement B distinguish independent estimation on cleaned data from upstream construction and screening. The raw export checks flow only. The Stata translation, unseeded bootstrap tolerance and absence of consequential coding errors remain explicit. |
| #2 | §4.2, Figure 2 and Tables 2, S10–S13 retain the early deficit and steeper slopes through year 9. Low effective degrees of freedom under state CR2 widen all 11 intervals across zero. No absence or individual leverage inference follows. |
| #3 | §4.3 and Tables 2, S10 and S14 distinguish the stable early gap from uncertain net narrowing, steady decline and equality. The spline changes shape alone, truncation changes both samples, and the even-year model also changes controls. Women contribute non-events after year 20. |
| #4 | §4.4 and Tables 1–2, S9–S11 separate the low-tenure gap on both measures from moderation. Simultaneous inference accounts for correlation within respondents and moves the rating lower bound from 0.045 to −0.001 at the same estimate of 0.509. |
| #5 | §4.1, Figure 1 and Tables S10–S11 support the pooled colleagues-minus-self contrast. With common second-stage slopes, the omitted preregistered model gives −19.4 and −11.5 percentage points for women and men. Both the gender difference and the moderated pathway contrast include zero in their intervals. |
| #6 | §4.1 and §5 retain self-report and question timing, credit the original observation in both genders and separate men’s indirect association from their uncertain overall shift. |
| #7 | §4.2 distinguishes zero-service coefficients from year 1. Table 2 labels full-sample reruns and reduced samples. The distinct pooled and factorial quantities remain separate in §4.1 and Figure 1. |

All seven Table 2 rows match the saved estimates and limits, including percentage-point conversions. The factorial index in §4.1 and the years 1–20 interaction *p* value in Table S11 retain their bindings. All 25 tables have captions. The verdict check passed with all three claims qualified. The prose audit reports two density advisories and no hard failures. All six output hashes match the render receipt.

Visual inspection covered changed pages 1–8, S8, S10–S36, S39, S41, S44, S46 and S50–S52. The combined PDF matched the standalone page layouts. No clipping, overlap or new typographic break appeared. Temporary rasters were removed.

GATE: PASS
