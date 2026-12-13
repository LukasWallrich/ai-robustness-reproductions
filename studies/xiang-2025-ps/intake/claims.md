# Claims: Xiang, Dorst & Gershman (2025), "On the Robustness and Provenance of the Gambler's Fallacy", *Psychological Science* 36(6), 451–464

**Page convention.** Pages are PDF pages of `intake/paper.pdf` (1–14). Journal page = PDF page + 450 (PDF p. 4 = journal p. 454). `targets.yaml` uses the same PDF pages.

**Shared design facts (all focal claims).** Online MTurk adults (US), 150 per experiment, five between-subjects experiments (1a, 1b, 2a, 2b, 3; total 750), no exclusions (PDF p. 3: "For these and subsequent experiments, we did not exclude any participants or observations."). Each participant sees 18 sequences of eight bingo-ball colours and predicts the ninth. The participant-level outcome is P(repeat): the participant's mean probability (Exp. 1a, 2a, 3: slider judgement of P(red), recoded to the terminal colour) or the proportion of trials on which the participant predicted the terminal colour would repeat (Exp. 1b, 2b: binary choice coded 0%/100%), on a 0–100% scale (PDF p. 4). In Experiments 2a/2b P(repeat) is computed separately for trials ending in the 60% colour and trials ending in the 40% colour (PDF p. 9; preregistration #183381). A gambler's fallacy is P(repeat) below the ground-truth probability of the terminal colour; negative Z and δ indicate that direction.

**Pipeline of every one-sample test (preregistered).** Lilliefors (Kolmogorov–Smirnov) normality test → if non-normal, one-sample Wilcoxon signed-rank test against the ground truth (Z, p, r); in addition a Bayesian one-sample t test against the ground truth (BF10, posterior median δ with 95% CrI). Every reported normality test rejected normality, so every primary frequentist test is a Wilcoxon test. The Bayesian t tests were added in the paper ("We additionally reported Bayesian t test results so that we could evaluate the evidence for the null hypothesis", PDF p. 4); they are not in the preregistrations.

**Authors' decision criterion (all claims).** Not stated explicitly. Usage implies two-sided α = .05 for the Wilcoxon tests (p = .076 and p = .304 called "not significantly different"; p = .025 called significant). No Bayes factor cutoff is stated; BF10 values are read verbally as evidence ratios (0.248 = "four times more likely under the null"; 2.097 = "two times more likely under the alternative"; 21.514 = "more than 20 times"). No multiplicity correction is mentioned. For regression terms the criterion is whether the 95% CrI excludes zero.

---

## Focal claims

### C1. Probability judgements about truly independent sequences show no (robust) gambler's fallacy

- **Quotes.**
  - Abstract, PDF p. 1: "In contrast to point predictions, which generated a significant gambler's fallacy, probabilistic predictions were not found to lead to a gambler's fallacy."
  - Exp. 1 Discussion, PDF p. 8: "We failed to observe the gambler's fallacy in participants' probability judgments (Experiment 1a)."
  - Exp. 2 Discussion, PDF p. 10: "As in the previous experiments, we did not find the gambler's fallacy consistently, and the effects we did find were still numerically small."
  - General Discussion, PDF pp. 11–12: "Overall, we failed to observe a robust gambler's fallacy in participants' probabilistic predictions (Experiments 1a and 2a)."
- **Plain language.** When people report a probability for the next outcome of an IID process whose generating probability they know, their average judged probability that the terminal streak will repeat does not fall reliably below the true probability.
- **Estimand.** Population location (median for the Wilcoxon test, mean for the Bayesian t test) of participant-level P(repeat), minus the ground-truth probability of the terminal colour.
- **Population.** US adult MTurk workers.
- **Design.** Between-subjects; each experiment is a single-group one-sample comparison against a known constant. Exp. 1a: p = .5 generator (N = 150). Exp. 2a: 60/40 generator, colour assignment randomised per participant (N = 150), analysed in two cells (terminal colour 60%; terminal colour 40%).
- **Unit and repetition.** Participant (one P(repeat) per participant per cell), averaged over 18 trials (Exp. 1a) or over the subset of the 18 trials ending in the given colour (Exp. 2a).
- **Manipulation/measure vs construct.** Construct: gambler's fallacy as a *probabilistic belief* that an independent event is less likely after a run. Measure: slider-reported probability that the next ball is red, re-expressed relative to the terminal colour. Sequences are generated on the fly as true Bernoulli draws, so any deviation from ground truth is a bias by definition.
- **Direction and scale.** Claim supported if P(repeat) does not differ from ground truth (or is not consistently below it); scale 0–100%.
- **How the parts combine.** A pattern across three cells (Exp. 1a 50%; Exp. 2a 60%; Exp. 2a 40%), read as "not robust / not consistent". The results are mixed: Exp. 1a and Exp. 2a-40% are non-significant with BF10 < 1, whereas Exp. 2a-60% is significant in the gambler's-fallacy direction (Z < 0, p < .001, BF10 > 400). The authors keep the claim by appealing to inconsistency across cells, small size and outliers ("As before, these effects seemed to be driven by a small percentage of outliers", PDF p. 9, followed by mean and median P(repeat)). The abstract's unqualified wording ("were not found to lead to a gambler's fallacy") is stronger than the 2a-60% cell supports; the General Discussion's "robust" qualifier is the accurate version.
- **Authors' criterion.** Non-significant Wilcoxon (α = .05 implied) plus BF10 < 1 read as evidence for the null; no BF cutoff stated.
- **Targets.** `e1a_*`, `e2a60_*`, `e2a40_*`; sample sizes `n_*` other than `n_e3_method`.

### C2. Point predictions about the same independent sequences do show a gambler's fallacy

- **Quotes.**
  - Abstract, PDF p. 1: "In contrast to point predictions, which generated a significant gambler's fallacy, …"
  - Exp. 1 Discussion, PDF p. 8: "In contrast, we observed the gambler's fallacy in point predictions (Experiment 1b)."
  - General Discussion, PDF p. 12: "By contrast, we observed the gambler's fallacy when participants made point predictions (Experiments 1b and 2b) …"
- **Plain language.** When people instead pick the colour of the next ball, they predict that the streak will repeat less often than the true probability.
- **Estimand.** Location of participant-level proportion of repeat predictions minus ground truth.
- **Population / design / unit.** As C1, but Exp. 1b (50%, N = 150) and Exp. 2b (60/40, N = 150; cells 60% and 40%); binary choice per trial.
- **Measure vs construct.** Point prediction (red vs blue) coded 0/100 and averaged. The authors note: "the meaning of this average is conceptually different for the two experiments and we are not directly comparing the two" (PDF p. 4). C1 versus C2 is therefore a contrast of two separate one-sample results, not a tested between-experiment difference.
- **Direction and scale.** P(repeat) below ground truth (negative Z, negative δ); 0–100%.
- **How the parts combine.** Pattern. Exp. 1b and Exp. 2b-40% are significant in the predicted direction; Exp. 2b-60% is not (p = .341, BF10 = 0.149). The authors state that the 2b-40% effect "was primarily driven by very long streak lengths" and that "The gambler's fallacy did not show up robustly in the 50% or 60% conditions" (PDF p. 9). That sentence appears in the Exp. 2b paragraph and so, as printed, contradicts the significant Exp. 1b (50%) point-prediction result. It may have been meant to refer to probability judgements; flagged as an unresolved ambiguity. The abstract claim rests most directly on Exp. 1b.
- **Authors' criterion.** Significant Wilcoxon (α = .05 implied) plus large BF10.
- **Targets.** `e1b_*`, `e2b60_*`, `e2b40_*`.

### C3. Point predictions cannot be reconstructed from probability judgements (the "provenance" claim)

- **Quotes.**
  - Abstract, PDF p. 1: "Moreover, the point predictions could not be reconstructed by sampling from the probability judgments. This suggests that the gambler's fallacy originates at the decision stage rather than in probabilistic reasoning, as posited by several leading theories."
  - Exp. 1 Discussion, PDF p. 8: "However, they were not well explained by a transformation of the probability judgments, suggesting that qualitatively different mechanisms underlie these two types of responses, and the locus of the effect is probably in the decision process rather than the perception of probability."
  - Exp. 2 Discussion, PDF p. 10: "Last, we still were not able to reconstruct point predictions from sampling from probability judgments."
  - General Discussion, PDF p. 12: "We were not able to reconstruct the fallacy apparent in point predictions from the probabilistic predictions using a simple sampling model." and "In sum, we have provided evidence that the gambler's fallacy likely originates at the decision stage rather than in probabilistic reasoning."
- **Plain language.** If each probability judgement from Exp. 1a/2a is converted into a choice, by sampling or by a threshold at the true probability, the resulting simulated choices do not match the real choices made in Exp. 1b/2b.
- **Estimand.** Difference between observed participant-level P(repeat) in the point-prediction experiment and model-generated P(repeat) derived from the probability-judgement experiment (and from ground truth for the objective model).
- **Design.** Model-based cross-experiment comparison: (i) subjective-probability sampling model (optional stopping, Bernoulli samples with mean = reported probability until one option leads by five samples; Zhu et al., 2024); (ii) objective-probability model (same, mean = ground truth); (iii) thresholding model (cutoff at the ground truth, equivalent to infinite samples); thresholds varied in Supplemental Fig. S1. Exp. 1a→1b and Exp. 2a→2b (60% and 40% cells).
- **Unit.** Participant-level P(repeat), observed and model-derived, compared across two independent groups; the paper does not say whether the Bayesian t test is two-sample or how model draws are aggregated.
- **Direction and scale.** Claim supported by a mismatch in either direction; 0–100%.
- **How the parts combine.** All conditions should show a mismatch. Evidence for the sampling models (i, ii) is **visual only** (Fig. 5b, Fig. S1); no statistics are printed for them. The only printed tests are Bayesian t tests for the thresholding model: Exp. 1 (BF10 ≈ 21.5), Exp. 2-60% (BF10 ≈ 2.1, read as failure to recover, though this is weak evidence and the δ CrI excludes zero), Exp. 2-40% (BF10 > 1,000). The step from "the mapping fails" to "originates at the decision stage" is an interpretive inference resting on C1 + C2 + C3 together. The authors acknowledge that other mappings might work (see limitations).
- **Preregistration.** Exp. 2 preregistration lists recovering point predictions by sampling as exploratory ("we will explore if we could recover point-predictions by sampling from the probability judgments"); the Exp. 1 preregistration does not mention it. The thresholding-model Bayesian t tests are not preregistered.
- **Authors' criterion.** Visual non-match for the sampling models; BF10 > 1 with δ CrI excluding zero for the thresholding model; no cutoff stated.
- **Targets.** `thr1_*`, `thr2_60_*`, `thr2_40_*`.

### C4. The gambler's fallacy in probability judgements reported by Rao and Hastie (2023) replicates with their non-IID sequences and differs from responses to IID sequences

- **Quotes.**
  - Exp. 3 Discussion, PDF pp. 10–11: "In Experiment 3, we replicated the small gambler's fallacy for the probabilistic predictions reported in Rao and Hastie (2023). A comparison between Experiments 1a and 3 revealed that Rao and Hastie's (2023) sequences did not have the same statistics as IID sequences; participants were clearly sensitive to this difference even though they were told in both experiments that the sequences were truly random. Still, the effects we observed were small, holding only for a small subset of participants and streak lengths. The effects likely resulted from nonrandomness in the sequences because we did not find them in Experiment 1a."
  - General Discussion, PDF p. 12: "… or when they were given correlated processes (Experiment 3), in which case the effect might be better characterized as a 'pseudo-gambler's fallacy.'"
- **Plain language.** With Rao and Hastie's pre-selected (non-independent) sequences, probability judgements do fall slightly below 50%, and more so than with truly random sequences, so the earlier finding probably reflects the stimuli, not a general bias.
- **Estimand.** (a) Location of P(repeat) minus 50% in Exp. 3; (b) difference in the location of P(repeat) between Exp. 3 and Exp. 1a.
- **Population / design.** MTurk adults; Exp. 3 (N = 150) uses Rao and Hastie's designed sequences (12 of 18 end in streak length 1; the rest in lengths 2–7; first sequence always length 1), with the same slider response as Exp. 1a. (a) one-sample test; (b) two-sample Wilcoxon test between independent experiments, run on different dates (non-randomised comparison).
- **Unit.** Participant-level P(repeat) averaged over 18 trials.
- **Direction and scale.** (a) below 50%; (b) Exp. 3 below Exp. 1a; 0–100%.
- **How the parts combine.** All: (a) significant below 50% and (b) significant difference from Exp. 1a. The "small, subset" qualifier rests on the percentage of participants below 40% (7.33%) and on visual streak-length patterns. The mixed-model quadratic term (CrI includes zero) is reported as characterisation only; see SC2.
- **Preregistration.** The Exp. 3 preregistration (#182280) covers only the one-sample test against 0.5. The two-sample comparison with Exp. 1a is not preregistered. Exp. 3 is presented in the intro and General Discussion as part of the "provenance" argument but not mentioned in the abstract.
- **Authors' criterion.** α = .05 implied for both Wilcoxon tests; BF10 for (a).
- **Targets.** `e3_*`, `e3vs1a_*`, `e3_pct_below40`, `n_e3_method`.

---

## Secondary claims (no targets required)

- **SC1. U-shaped relation between terminal streak length and repeat predictions in point predictions (Exp. 1b).** PDF p. 8: "We found a positive effect for the quadratic term (b = 1.58), and the 95% CrI—95% CrI = [0.82, 2.32]—excluded zero. This finding was consistent with the U-shape in Figure 5b." Table 1, PDF p. 8 (Bayesian mixed model `P(repeat) ~ 1 + streak length² + streak length + (1 + streak length² + streak length | participant)`). Labelled "an exploratory analysis" in the paper, although the Exp. 1 preregistration lists this mixed-effects regression as a secondary analysis for the point-estimate experiment (preregistration #181203, item 8). The preregistration does not say the model is Bayesian. Note Table 1 prints the Exp. 1b linear-term CrI as "[−21.40, 10.24]"; the upper bound's sign looks inconsistent with the estimate −15.85 (SE 2.88), which suggests a dropped minus sign in print.
- **SC2. No reliable quadratic streak-length effect in Exp. 3.** PDF p. 10: "The coefficient of the quadratic term was positive (b = 0.12), but the 95% CrI—95% CrI = [−0.12, 0.37], did not exclude zero." Table 1, PDF p. 8.
- **SC3. A representativeness-heuristic model cannot capture probability judgements or point predictions.** PDF p. 8: "As shown in Figures 5a and 5b, the representativeness model was unable to capture the data." General Discussion, PDF p. 12: "…suggesting that the representativeness heuristic alone cannot explain the two judgments." Visual evidence only.
- **SC4. Rao and Hastie's (2023) bingo50 data are non-normal and driven by a small group.** PDF p. 4: "A Lilliefors (Kolmogorov-Smirnov) test for normality indicated that the data were not normally distributed (D = 0.13, p < .001)." Reanalysis of external data; Fig. 3.
- **SC5. The RH sequences have a different terminal-streak-length distribution from IID sequences.** PDF p. 10 and Fig. 6a (descriptive; no test).
- **SC6. The Exp. 2b 40% point-prediction effect is driven by very long streaks.** PDF p. 9: "This effect was primarily driven by very long streak lengths (when all eight balls are in the color with 40% probability; see Fig. 5b)." Visual.

---

## Authors' stated limitations (verbatim)

- PDF p. 4: "Note that the meaning of this average is conceptually different for the two experiments and we are not directly comparing the two."
- PDF p. 4: "Note that given our large sample sizes (N = 150 for each experiment), we could apply the t test even if the data were not normally distributed."
- PDF p. 9: "As before, these effects seemed to be driven by a small percentage of outliers."
- PDF p. 9: "The gambler's fallacy did not show up robustly in the 50% or 60% conditions, presumably because seeing such long streaks of a low-probability event makes people suspicious that the process is not following the described structure."
- PDF p. 12: "There is conceivably some other mapping from probabilistic to point predictions, but existing models do not specify what this might look like."
- PDF p. 12: "Our results do not rule out the possibility that the probability judgments participants reported do not reflect their internal model of probabilistic reasoning because people have difficulty reporting precise probability judgments, especially with an unfamiliar task and an unfamiliar elicitation mechanism (Gigerenzer, 1991, 1993)."
- PDF p. 12: "The current research is potentially limited to MTurk workers; therefore, future work is needed to comprehensively test this idea."

## Data availability and exemptions

- No exemptions. For each experiment set (PDF pp. 2–3, repeated on p. 13): "Data: All primary data are publicly available (https://osf.io/67nsd). Analysis scripts: All analysis scripts are publicly available (https://osf.io/67nsd)." OSF registration: https://doi.org/10.17605/OSF.IO/VRU6Y (PDF p. 2). "There were no deviations from the preregistration" is stated for all three preregistrations.
- Fig. S1 (sampling-threshold variants) is in the Supplemental Material, which is not in this packet.

## Discrepancies and ambiguities noted for reviewers

1. PDF p. 3 says Exp. 1a/1b participants "received $2.50 to complete eight trials", but the procedure and all other sections say 18 trials.
2. Every effect is described as originating in the decision stage, but the C1/C2 contrast is between separate one-sample tests, and the authors explicitly do not compare the two experiments directly.
3. The Exp. 2a 60% cell shows a significant gambler's fallacy in probability judgements (BF10 = 421.921). C1's "not robust" wording depends on treating this as outlier-driven.
4. The sentence on PDF p. 9 "did not show up robustly in the 50% or 60% conditions" sits in the Exp. 2b (point prediction) paragraph but conflicts with the significant Exp. 1b point-prediction result (see C2).
5. The Bayesian t test prior, the software used, and whether the thresholding-model comparisons are two-sample or paired are not reported. Wilcoxon effect size r is not defined (presumably Z/√N).
6. Verbal BF paraphrases ("four times", "more than 400 times", "six times", "more than 20 times", "two times", "more than 200 times", "1,000 times") restate the BF10 values and are not separate targets.
7. Table 1, Exp. 1b linear-term CrI upper bound printed as positive 10.24 (see SC1).
