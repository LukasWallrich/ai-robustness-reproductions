# Call IDs are physical line numbers in original/replication code.do.
#
# Main Text
#

# bonus expectations

step(7, fit("reg", s2_tokens_mean ~ factor(cond), workers, sample == 1 & study == 2), model = TRUE)
step(8, fit("mixed", bonus_chance ~ factor(cond), workers, sample == 1, random_study = TRUE), model = TRUE)
step(9, residual_df(last_fit))
step(10, fit("reg", s2_performance_slope ~ factor(cond), workers, sample == 1 & study == 2), model = TRUE)
step(11, fit("mixed", performance_slope ~ factor(cond), workers, sample == 1, random_study = TRUE), model = TRUE)
step(12, residual_df(last_fit))

# work effort meta-analysis
# see spreadsheet for mini meta-analysis calculations. These materials do not provide df.

step(17, fit("reg", z_ln_effort ~ z_performance_slope, workers, sample == 1 & study == 2), model = TRUE)
step(18, fit("mixed", z_ln_effort ~ z_performance_slope, workers, sample == 1 & (is.na(study) | study >= 3), random_study = TRUE), model = TRUE)
step(19, residual_df(last_fit))

# manager survey
step(22, describe(managers, c("warmth_cent", "comp_cent", "prefer_cent", "promote_bonus_cent", "hire_cent", "work_outcome_cent"), TRUE, by_study = FALSE))

step(24, skew_test(managers, "warmth_cent", TRUE))
step(25, skew_test(managers, "comp_cent", TRUE))
step(26, skew_test(managers, "prefer_cent", TRUE))
step(27, skew_test(managers, "promote_bonus_cent", TRUE))
step(28, skew_test(managers, "hire_cent", TRUE))
step(29, skew_test(managers, "work_outcome_cent", TRUE))

step(31, one_sample(managers, "warmth_cent"))
step(32, one_sample(managers, "comp_cent"))
step(33, one_sample(managers, "prefer_cent"))
step(34, one_sample(managers, "promote_bonus_cent"))
step(35, one_sample(managers, "hire_cent"))

step(37, fit("reg", warmth_cent ~ age_cent + women_nonbin + nonwhite + college + income_cent + sses_cent + factor(manage_num) + pol_cent, managers, TRUE), model = TRUE)
step(38, fit("reg", comp_cent ~ age_cent + women_nonbin + nonwhite + college + income_cent + sses_cent + factor(manage_num) + pol_cent, managers, TRUE), model = TRUE)
step(39, fit("reg", prefer_cent ~ age_cent + women_nonbin + nonwhite + college + income_cent + sses_cent + factor(manage_num) + pol_cent, managers, TRUE), model = TRUE)
step(40, fit("reg", promote_bonus_cent ~ age_cent + women_nonbin + nonwhite + college + income_cent + sses_cent + factor(manage_num) + pol_cent, managers, TRUE), model = TRUE)
step(41, fit("reg", hire_cent ~ age_cent + women_nonbin + nonwhite + college + income_cent + sses_cent + factor(manage_num) + pol_cent, managers, TRUE), model = TRUE)

#
# Supplementary Information
#

# Table S2
step(48, two_sample(workers, "age", (is.na(study) | study >= 4), proportion = FALSE))
step(49, two_sample(workers, "woman_other", (is.na(study) | study >= 4), proportion = TRUE))
step(50, two_sample(workers, "nonwhite", (is.na(study) | study >= 4), proportion = TRUE))
step(51, two_sample(workers, "college", (is.na(study) | study >= 4), proportion = TRUE))
step(52, two_sample(workers, "working", (is.na(study) | study >= 4), proportion = TRUE))
step(53, two_sample(workers, "manage", (is.na(study) | study >= 4), proportion = TRUE))
step(54, two_sample(workers, "house_income", (is.na(study) | study >= 4), proportion = FALSE))
step(55, two_sample(workers, "sses", (is.na(study) | study >= 4), proportion = FALSE))
step(56, two_sample(workers, "pol", (is.na(study) | study >= 4), proportion = FALSE))


# Table S3, Figure S1
step(60, fit("reg", s2_tokens_0 ~ factor(cond), workers, sample == 1), model = TRUE)
step(61, margins_levels(last_fit, c("cond")))
step(62, fit("reg", s2_tokens_2 ~ factor(cond), workers, sample == 1), model = TRUE)
step(63, margins_levels(last_fit, c("cond")))
step(64, fit("reg", s2_tokens_4 ~ factor(cond), workers, sample == 1), model = TRUE)
step(65, margins_levels(last_fit, c("cond")))
step(66, fit("reg", s2_tokens_6 ~ factor(cond), workers, sample == 1), model = TRUE)
step(67, margins_levels(last_fit, c("cond")))
step(68, fit("reg", s2_tokens_8 ~ factor(cond), workers, sample == 1), model = TRUE)
step(69, margins_levels(last_fit, c("cond")))
step(70, fit("reg", s2_tokens_10 ~ factor(cond), workers, sample == 1), model = TRUE)
step(71, margins_levels(last_fit, c("cond")))
step(72, fit("reg", s2_tokens_mean ~ factor(cond), workers, sample == 1), model = TRUE)
step(73, margins_levels(last_fit, c("cond")))


# Table S4, Figure S2
step(77, fit("reg", muchlower_score ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(78, margins_levels(last_fit, c("cond")))
step(79, fit("reg", lower_score ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(80, margins_levels(last_fit, c("cond")))
step(81, fit("reg", same_score ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(82, margins_levels(last_fit, c("cond")))
step(83, fit("reg", higher_score ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(84, margins_levels(last_fit, c("cond")))
step(85, fit("reg", muchhigher_score ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(86, margins_levels(last_fit, c("cond")))
step(87, fit("reg", bonus_chance ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(88, margins_levels(last_fit, c("cond")))


# Table S5, Figure S3
step(92, fit("reg", muchlower_score ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(93, margins_levels(last_fit, c("cond")))
step(94, fit("reg", lower_score ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(95, margins_levels(last_fit, c("cond")))
step(96, fit("reg", same_score ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(97, margins_levels(last_fit, c("cond")))
step(98, fit("reg", higher_score ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(99, margins_levels(last_fit, c("cond")))
step(100, fit("reg", muchhigher_score ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(101, margins_levels(last_fit, c("cond")))
step(102, fit("reg", bonus_chance ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(103, margins_levels(last_fit, c("cond")))


# Table S6, Figure S4
step(107, fit("reg", muchlower_score ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(108, margins_levels(last_fit, c("cond")))
step(109, fit("reg", lower_score ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(110, margins_levels(last_fit, c("cond")))
step(111, fit("reg", same_score ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(112, margins_levels(last_fit, c("cond")))
step(113, fit("reg", higher_score ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(114, margins_levels(last_fit, c("cond")))
step(115, fit("reg", muchhigher_score ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(116, margins_levels(last_fit, c("cond")))
step(117, fit("reg", bonus_chance ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(118, margins_levels(last_fit, c("cond")))


# Table S7, Figure S5
step(122, fit("mixed", muchlower_score ~ factor(cond), workers, sample == 1, random_study = TRUE), model = TRUE)
step(123, margins_levels(last_fit, c("cond")))
step(124, fit("mixed", lower_score ~ factor(cond), workers, sample == 1, random_study = TRUE), model = TRUE)
step(125, margins_levels(last_fit, c("cond")))
step(126, fit("mixed", same_score ~ factor(cond), workers, sample == 1, random_study = TRUE), model = TRUE)
step(127, margins_levels(last_fit, c("cond")))
step(128, fit("mixed", higher_score ~ factor(cond), workers, sample == 1, random_study = TRUE), model = TRUE)
step(129, margins_levels(last_fit, c("cond")))
step(130, fit("mixed", muchhigher_score ~ factor(cond), workers, sample == 1, random_study = TRUE), model = TRUE)
step(131, margins_levels(last_fit, c("cond")))


# Table S8
# meta-analysis results taken from meta-analysis spreadsheet
step(136, fit("reg", z_effort ~ factor(cond), workers, sample == 1 & study == 1), model = TRUE)
step(137, pairwise(last_fit))
step(138, information_criteria(last_fit))
step(139, fit("reg", z_effort ~ factor(cond), workers, sample == 1 & study == 2), model = TRUE)
step(140, pairwise(last_fit))
step(141, information_criteria(last_fit))
step(142, fit("reg", z_effort ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(143, pairwise(last_fit))
step(144, information_criteria(last_fit))
step(145, fit("reg", z_effort ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(146, pairwise(last_fit))
step(147, information_criteria(last_fit))
step(148, fit("reg", z_effort ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(149, pairwise(last_fit))
step(150, information_criteria(last_fit))
step(151, fit("mixed", z_effort ~ factor(cond), workers, sample == 1 & (is.na(study) | study >= 3), random_study = TRUE), model = TRUE)
step(152, pairwise(last_fit))
step(153, information_criteria(last_fit))

step(155, fit("reg", z_ln_effort ~ factor(cond), workers, sample == 1 & study == 1), model = TRUE)
step(156, pairwise(last_fit))
step(157, information_criteria(last_fit))
step(158, fit("reg", z_ln_effort ~ factor(cond), workers, sample == 1 & study == 2), model = TRUE)
step(159, pairwise(last_fit))
step(160, information_criteria(last_fit))
step(161, fit("reg", z_ln_effort ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(162, pairwise(last_fit))
step(163, information_criteria(last_fit))
step(164, fit("reg", z_ln_effort ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(165, pairwise(last_fit))
step(166, information_criteria(last_fit))
step(167, fit("reg", z_ln_effort ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(168, pairwise(last_fit))
step(169, information_criteria(last_fit))
step(170, fit("mixed", z_ln_effort ~ factor(cond), workers, sample == 1 & (is.na(study) | study >= 3), random_study = TRUE), model = TRUE)
step(171, pairwise(last_fit))
step(172, information_criteria(last_fit))

step(174, fit("reg", z_sqrt_effort ~ factor(cond), workers, sample == 1 & study == 1), model = TRUE)
step(175, pairwise(last_fit))
step(176, information_criteria(last_fit))
step(177, fit("reg", z_sqrt_effort ~ factor(cond), workers, sample == 1 & study == 2), model = TRUE)
step(178, pairwise(last_fit))
step(179, information_criteria(last_fit))
step(180, fit("reg", z_sqrt_effort ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(181, pairwise(last_fit))
step(182, information_criteria(last_fit))
step(183, fit("reg", z_sqrt_effort ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(184, pairwise(last_fit))
step(185, information_criteria(last_fit))
step(186, fit("reg", z_sqrt_effort ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(187, pairwise(last_fit))
step(188, information_criteria(last_fit))
step(189, fit("mixed", z_sqrt_effort ~ factor(cond), workers, sample == 1 & (is.na(study) | study >= 3), random_study = TRUE), model = TRUE)
step(190, pairwise(last_fit))
step(191, information_criteria(last_fit))


# Tables S9a and S9b
step(195, fit("reg", tokens ~ factor(cond), workers, sample == 1 & study == 1), model = TRUE)
step(196, pairwise(last_fit))
step(197, fit("reg", tokens ~ factor(cond), workers, sample == 1 & study == 2), model = TRUE)
step(198, pairwise(last_fit))
step(199, fit("reg", numbersearches ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(200, pairwise(last_fit))
step(201, fit("reg", numbersearches ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(202, pairwise(last_fit))
step(203, fit("reg", numbersearches ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(204, pairwise(last_fit))
step(205, fit("mixed", numbersearches ~ factor(cond), workers, sample == 1 & (is.na(study) | study >= 3), random_study = TRUE), model = TRUE)
step(206, pairwise(last_fit))

step(208, fit("reg", ln_numbersearches ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(209, pairwise(last_fit))
step(210, fit("reg", ln_numbersearches ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(211, pairwise(last_fit))
step(212, fit("reg", ln_numbersearches ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(213, pairwise(last_fit))
step(214, fit("mixed", ln_numbersearches ~ factor(cond), workers, sample == 1 & (is.na(study) | study >= 3), random_study = TRUE), model = TRUE)
step(215, pairwise(last_fit))

step(217, fit("reg", sqrt_numbersearches ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(218, pairwise(last_fit))
step(219, fit("reg", sqrt_numbersearches ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(220, pairwise(last_fit))
step(221, fit("reg", sqrt_numbersearches ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(222, pairwise(last_fit))
step(223, fit("mixed", sqrt_numbersearches ~ factor(cond), workers, sample == 1 & (is.na(study) | study >= 3), random_study = TRUE), model = TRUE)
step(224, pairwise(last_fit))

step(226, fit("poisson", numbersearches ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(227, pairwise(last_fit))
step(228, fit("poisson", numbersearches ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(229, pairwise(last_fit))
step(230, fit("poisson", numbersearches ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(231, pairwise(last_fit))
step(232, fit("poisson", numbersearches ~ factor(cond), workers, sample == 1 & (is.na(study) | study >= 3), random_study = TRUE), model = TRUE)
step(233, pairwise(last_fit))

step(235, fit("nbreg", numbersearches ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(236, pairwise(last_fit))
step(237, fit("nbreg", numbersearches ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(238, pairwise(last_fit))
step(239, fit("nbreg", numbersearches ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(240, pairwise(last_fit))
step(241, fit("nbreg", numbersearches ~ factor(cond), workers, sample == 1 & (is.na(study) | study >= 3), random_study = TRUE), model = TRUE)
step(242, pairwise(last_fit))


# Table S12
step(246, fit("reg", percent ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(247, fit("reg", percent ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(248, fit("reg", percent ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(249, fit("mixed", percent ~ factor(cond), workers, sample == 1, random_study = TRUE), model = TRUE)
step(250, residual_df(last_fit))


# Table S13
step(254, fit("reg", z_performance_slope ~ factor(cond), workers, sample == 1 & study == 2), model = TRUE)
step(255, fit("reg", z_performance_slope ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(256, fit("reg", z_performance_slope ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(257, fit("reg", z_performance_slope ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(258, fit("mixed", z_performance_slope ~ factor(cond), workers, sample == 1, random_study = TRUE), model = TRUE)


# Table S14
step(262, fit("reg", s2_performance_slope ~ factor(cond), workers, sample == 1 & study == 2), model = TRUE)
step(263, fit("reg", performance_slope ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(264, fit("reg", performance_slope ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(265, fit("reg", performance_slope ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(266, fit("mixed", performance_slope ~ factor(cond), workers, sample == 1, random_study = TRUE), model = TRUE)


# Table S15
step(270, decompose("reg", z_effort ~ factor(cond), "z_slope", workers, sample == 1))
step(271, decompose("reg", z_ln_effort ~ factor(cond), "z_slope", workers, sample == 1))
step(272, decompose("reg", z_sqrt_effort ~ factor(cond), "z_slope", workers, sample == 1))


# Table S16
step(276, decompose("nbreg", numbersearches ~ factor(cond), "z_slope", workers, sample == 1))

# Table S17
step(279, fit("mixed", z_effort ~ factor(cond), workers, sample == 1 & (is.na(study) | study >= 2), random_study = TRUE), model = TRUE)
step(280, fit("mixed", z_effort ~ factor(cond) + z_performance_slope, workers, sample == 1 & (is.na(study) | study >= 2), random_study = TRUE), model = TRUE)
step(281, fit("mixed", z_ln_effort ~ factor(cond), workers, sample == 1 & (is.na(study) | study >= 2), random_study = TRUE), model = TRUE)
step(282, fit("mixed", z_ln_effort ~ factor(cond) + z_performance_slope, workers, sample == 1 & (is.na(study) | study >= 2), random_study = TRUE), model = TRUE)
step(283, fit("mixed", z_sqrt_effort ~ factor(cond), workers, sample == 1 & (is.na(study) | study >= 2), random_study = TRUE), model = TRUE)
step(284, fit("mixed", z_sqrt_effort ~ factor(cond) + z_performance_slope, workers, sample == 1 & (is.na(study) | study >= 2), random_study = TRUE), model = TRUE)
step(285, fit("menbreg", numbersearches ~ factor(cond), workers, sample == 1, random_study = TRUE), model = TRUE)
step(286, fit("menbreg", numbersearches ~ factor(cond) + z_performance_slope, workers, sample == 1, random_study = TRUE), model = TRUE)

# Figure S7
step(289, fit("mixed", numbersearches ~ factor(cond) + z_performance_slope, workers, sample == 1, random_study = TRUE), model = TRUE)
step(290, margins_at(last_fit, data.frame(z_performance_slope = -2:2)))
step(291, fit("mixed", ln_numbersearches ~ factor(cond) + z_performance_slope, workers, sample == 1, random_study = TRUE), model = TRUE)
step(292, margins_at(last_fit, data.frame(z_performance_slope = -2:2)))
step(293, fit("mixed", sqrt_numbersearches ~ factor(cond) + z_performance_slope, workers, sample == 1, random_study = TRUE), model = TRUE)
step(294, margins_at(last_fit, data.frame(z_performance_slope = -2:2)))
step(295, fit("menbreg", numbersearches ~ factor(cond) + z_performance_slope, workers, sample == 1, random_study = TRUE), model = TRUE)
step(296, margins_at(last_fit, data.frame(z_performance_slope = -2:2)))

# Table S19
step(299, describe(workers, c("tokens"), sample == 1, by_study = TRUE))
step(300, skew_test(workers, "tokens", sample == 1 & study == 1))
step(301, skew_test(workers, "tokens", sample == 1 & study == 2))
step(302, describe(workers, c("numbersearches"), sample == 1, by_study = TRUE))
step(303, skew_test(workers, "numbersearches", sample == 1 & study == 1))
step(304, skew_test(workers, "numbersearches", sample == 1 & study == 2))
step(305, skew_test(workers, "z_effort", sample == 1))
step(306, describe(workers, c("ln_numbersearches"), sample == 1, by_study = TRUE))
step(307, skew_test(workers, "ln_numbersearches", sample == 1 & study == 3))
step(308, skew_test(workers, "ln_numbersearches", sample == 1 & study == 4))
step(309, skew_test(workers, "ln_numbersearches", sample == 1 & study == 5))
step(310, skew_test(workers, "z_ln_effort", sample == 1))
step(311, describe(workers, c("sqrt_numbersearches"), sample == 1, by_study = TRUE))
step(312, skew_test(workers, "sqrt_numbersearches", sample == 1 & study == 3))
step(313, skew_test(workers, "sqrt_numbersearches", sample == 1 & study == 4))
step(314, skew_test(workers, "sqrt_numbersearches", sample == 1 & study == 5))
step(315, skew_test(workers, "z_sqrt_effort", sample == 1))


# Table S20
# AIC and BIC from TableS8
step(320, fit("reg", z_effort ~ 1, workers, sample == 1 & study == 3), model = TRUE)
step(321, store_fit("null", last_fit))
step(322, fit("reg", z_effort ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(323, store_fit("main", last_fit))
step(324, likelihood_ratio(stored$null, stored$main))

step(326, fit("reg", z_ln_effort ~ 1, workers, sample == 1 & study == 3), model = TRUE)
step(327, store_fit("null", last_fit))
step(328, fit("reg", z_ln_effort ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(329, store_fit("main", last_fit))
step(330, likelihood_ratio(stored$null, stored$main))

step(332, fit("reg", z_sqrt_effort ~ 1, workers, sample == 1 & study == 3), model = TRUE)
step(333, store_fit("null", last_fit))
step(334, fit("reg", z_sqrt_effort ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(335, store_fit("main", last_fit))
step(336, likelihood_ratio(stored$null, stored$main))

step(338, fit("poisson", numbersearches ~ 1, workers, sample == 1 & study == 3), model = TRUE)
step(339, store_fit("null", last_fit))
step(340, fit("poisson", numbersearches ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(341, store_fit("main", last_fit))
step(342, likelihood_ratio(stored$null, stored$main))

step(344, fit("nbreg", numbersearches ~ 1, workers, sample == 1 & study == 3), model = TRUE)
step(345, store_fit("null", last_fit))
step(346, fit("nbreg", numbersearches ~ factor(cond), workers, sample == 1 & study == 3), model = TRUE)
step(347, store_fit("main", last_fit))
step(348, likelihood_ratio(stored$null, stored$main))

step(350, fit("reg", z_effort ~ 1, workers, sample == 1 & study == 4), model = TRUE)
step(351, store_fit("null", last_fit))
step(352, fit("reg", z_effort ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(353, store_fit("main", last_fit))
step(354, likelihood_ratio(stored$null, stored$main))

step(356, fit("reg", z_ln_effort ~ 1, workers, sample == 1 & study == 4), model = TRUE)
step(357, store_fit("null", last_fit))
step(358, fit("reg", z_ln_effort ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(359, store_fit("main", last_fit))
step(360, likelihood_ratio(stored$null, stored$main))

step(362, fit("reg", z_sqrt_effort ~ 1, workers, sample == 1 & study == 4), model = TRUE)
step(363, store_fit("null", last_fit))
step(364, fit("reg", z_sqrt_effort ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(365, store_fit("main", last_fit))
step(366, likelihood_ratio(stored$null, stored$main))

step(368, fit("poisson", numbersearches ~ 1, workers, sample == 1 & study == 4), model = TRUE)
step(369, store_fit("null", last_fit))
step(370, fit("poisson", numbersearches ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(371, store_fit("main", last_fit))
step(372, likelihood_ratio(stored$null, stored$main))

step(374, fit("nbreg", numbersearches ~ 1, workers, sample == 1 & study == 4), model = TRUE)
step(375, store_fit("null", last_fit))
step(376, fit("nbreg", numbersearches ~ factor(cond), workers, sample == 1 & study == 4), model = TRUE)
step(377, store_fit("main", last_fit))
step(378, likelihood_ratio(stored$null, stored$main))

step(380, fit("reg", z_effort ~ 1, workers, sample == 1 & study == 5), model = TRUE)
step(381, store_fit("null", last_fit))
step(382, fit("reg", z_effort ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(383, store_fit("main", last_fit))
step(384, likelihood_ratio(stored$null, stored$main))

step(386, fit("reg", z_ln_effort ~ 1, workers, sample == 1 & study == 5), model = TRUE)
step(387, store_fit("null", last_fit))
step(388, fit("reg", z_ln_effort ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(389, store_fit("main", last_fit))
step(390, likelihood_ratio(stored$null, stored$main))

step(392, fit("reg", z_sqrt_effort ~ 1, workers, sample == 1 & study == 5), model = TRUE)
step(393, store_fit("null", last_fit))
step(394, fit("reg", z_sqrt_effort ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(395, store_fit("main", last_fit))
step(396, likelihood_ratio(stored$null, stored$main))

step(398, fit("poisson", numbersearches ~ 1, workers, sample == 1 & study == 5), model = TRUE)
step(399, store_fit("null", last_fit))
step(400, fit("poisson", numbersearches ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(401, store_fit("main", last_fit))
step(402, likelihood_ratio(stored$null, stored$main))

step(404, fit("nbreg", numbersearches ~ 1, workers, sample == 1 & study == 5), model = TRUE)
step(405, store_fit("null", last_fit))
step(406, fit("nbreg", numbersearches ~ factor(cond), workers, sample == 1 & study == 5), model = TRUE)
step(407, store_fit("main", last_fit))
step(408, likelihood_ratio(stored$null, stored$main))

step(410, fit("mixed", z_effort ~ 1, workers, sample == 1, random_study = TRUE), model = TRUE)
step(411, store_fit("null", last_fit))
step(412, fit("mixed", z_effort ~ factor(cond), workers, sample == 1, random_study = TRUE), model = TRUE)
step(413, store_fit("main", last_fit))
step(414, likelihood_ratio(stored$null, stored$main))

step(416, fit("mixed", z_ln_effort ~ 1, workers, sample == 1, random_study = TRUE), model = TRUE)
step(417, store_fit("null", last_fit))
step(418, fit("mixed", z_ln_effort ~ factor(cond), workers, sample == 1, random_study = TRUE), model = TRUE)
step(419, store_fit("main", last_fit))
step(420, likelihood_ratio(stored$null, stored$main))

step(422, fit("mixed", z_sqrt_effort ~ 1, workers, sample == 1, random_study = TRUE), model = TRUE)
step(423, store_fit("null", last_fit))
step(424, fit("mixed", z_sqrt_effort ~ factor(cond), workers, sample == 1, random_study = TRUE), model = TRUE)
step(425, store_fit("main", last_fit))
step(426, likelihood_ratio(stored$null, stored$main))

step(428, fit("mepoisson", numbersearches ~ 1, workers, sample == 1, random_study = TRUE), model = TRUE)
step(429, store_fit("null", last_fit))
step(430, fit("mepoisson", numbersearches ~ factor(cond), workers, sample == 1, random_study = TRUE), model = TRUE)
step(431, store_fit("main", last_fit))
step(432, likelihood_ratio(stored$null, stored$main))

step(434, fit("menbreg", numbersearches ~ 1, workers, sample == 1, random_study = TRUE), model = TRUE)
step(435, store_fit("null", last_fit))
step(436, fit("menbreg", numbersearches ~ factor(cond), workers, sample == 1, random_study = TRUE), model = TRUE)
step(437, store_fit("main", last_fit))
step(438, likelihood_ratio(stored$null, stored$main))


# Table S22
step(442, fit("reg", muchlower_score ~ factor(cond) * factor(s5_majority), workers, sample == 1 & study == 5), model = TRUE)
step(443, margins_levels(last_fit, c("cond", "s5_majority")))
step(444, fit("reg", lower_score ~ factor(cond) * factor(s5_majority), workers, sample == 1 & study == 5), model = TRUE)
step(445, margins_levels(last_fit, c("cond", "s5_majority")))
step(446, fit("reg", same_score ~ factor(cond) * factor(s5_majority), workers, sample == 1 & study == 5), model = TRUE)
step(447, margins_levels(last_fit, c("cond", "s5_majority")))
step(448, fit("reg", higher_score ~ factor(cond) * factor(s5_majority), workers, sample == 1 & study == 5), model = TRUE)
step(449, margins_levels(last_fit, c("cond", "s5_majority")))
step(450, fit("reg", muchhigher_score ~ factor(cond) * factor(s5_majority), workers, sample == 1 & study == 5), model = TRUE)
step(451, margins_levels(last_fit, c("cond", "s5_majority")))
step(452, fit("reg", bonus_chance ~ factor(cond) * factor(s5_majority), workers, sample == 1 & study == 5), model = TRUE)
step(453, margins_levels(last_fit, c("cond", "s5_majority")))

# Table S23
step(456, fit("reg", numbersearches ~ factor(cond) + factor(s5_majority), workers, sample == 1), model = TRUE)
step(457, information_criteria(last_fit))
step(458, fit("reg", numbersearches ~ factor(cond) * factor(s5_majority), workers, sample == 1), model = TRUE)
step(459, information_criteria(last_fit))

step(461, fit("reg", ln_numbersearches ~ factor(cond) + factor(s5_majority), workers, sample == 1), model = TRUE)
step(462, information_criteria(last_fit))
step(463, fit("reg", ln_numbersearches ~ factor(cond) * factor(s5_majority), workers, sample == 1), model = TRUE)
step(464, information_criteria(last_fit))

step(466, fit("reg", sqrt_numbersearches ~ factor(cond) + factor(s5_majority), workers, sample == 1), model = TRUE)
step(467, information_criteria(last_fit))
step(468, fit("reg", sqrt_numbersearches ~ factor(cond) * factor(s5_majority), workers, sample == 1), model = TRUE)
step(469, information_criteria(last_fit))

step(471, fit("poisson", numbersearches ~ factor(cond) + factor(s5_majority), workers, sample == 1), model = TRUE)
step(472, information_criteria(last_fit))
step(473, fit("poisson", numbersearches ~ factor(cond) * factor(s5_majority), workers, sample == 1), model = TRUE)
step(474, information_criteria(last_fit))

step(476, fit("nbreg", numbersearches ~ factor(cond) + factor(s5_majority), workers, sample == 1), model = TRUE)
step(477, information_criteria(last_fit))
step(478, fit("nbreg", numbersearches ~ factor(cond) * factor(s5_majority), workers, sample == 1), model = TRUE)
step(479, information_criteria(last_fit))
