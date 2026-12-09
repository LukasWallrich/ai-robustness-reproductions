#Diversity Ideologies & White Resistance
#Study 5 Supplemental Analysis Script

#Loading Relevant Packages

library(haven)
library(rstan)
library(ggmcmc)
library(brms)
library(tidyr)
library(psych)
library(BayesCombo)
library(emmeans)
library(car)
library(Hmisc)
library(dplyr)
library(lsr)

# Loading Relevant Data ---------------------------------------------------

##Loading Data File

WR5 <- read_spss(file="~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Study 5/WR+DE Study 5 Data File.sav")

##Creating Diversity Factor

WR5$Diversity.f <- as.factor(WR5$Diversity)

contrasts(WR5$Diversity.f) <- contr.treatment(4, base = 2)

##Creating Diversity Dummy Codes

WR5$DiversityCBMC.f <- NA
WR5$DiversityCBMC.f[WR5$Diversity.f == 1] <- -0.5
WR5$DiversityCBMC.f[WR5$Diversity.f == 2] <- 0.5

WR5$DiversityMCAIM.f <- NA
WR5$DiversityMCAIM.f[WR5$Diversity.f == 2] <- -0.5
WR5$DiversityMCAIM.f[WR5$Diversity.f == 4] <- 0.5

WR5$DiversityMCControl.f <- NA
WR5$DiversityMCControl.f[WR5$Diversity.f == 2] <- -0.5
WR5$DiversityMCControl.f[WR5$Diversity.f == 3] <- 0.5

##Subsetting Data for Analyses

WR5_CBMC <- subset(WR5, is.na(WR5$DiversityCBMC.f) == FALSE)
WR5_MCAIM <- subset(WR5, is.na(WR5$DiversityMCAIM.f) == FALSE)

##Creating Predictors

WR5_CBMC$Diversity.f <- as.numeric(WR5_CBMC$Diversity.f)
WR5_CBMC$Diversity.f[WR5_CBMC$Diversity.f == 1] <- -0.5
WR5_CBMC$Diversity.f[WR5_CBMC$Diversity.f == 2] <- 0.5
table(WR5_CBMC$Diversity.f)

WR5_MCAIM$Diversity.f <- as.numeric(WR5_MCAIM$Diversity.f)
WR5_MCAIM$Diversity.f[WR5_MCAIM$Diversity.f == 2] <- -0.5
WR5_MCAIM$Diversity.f[WR5_MCAIM$Diversity.f == 4] <- 0.5
table(WR5_MCAIM$Diversity.f)


# Descriptives of Manipulation Checks -------------------------------------

describeBy(WR5$GD_Valued, group=WR5$Diversity.f)
describeBy(WR5$GD_Acknowledged, group=WR5$Diversity.f)
describeBy(WR5$Whites_Included, group=WR5$Diversity.f)
describeBy(WR5$Whites_Valued, group=WR5$Diversity.f)
describeBy(WR5$Minorities_Valued, group=WR5$Diversity.f)

# Manipulation Checks -----------------------------------------------------

##Effect of Diversity Ideology on Value of Group Differences

leveneTest(GD_Valued~Diversity.f, data=WR5)

describeBy(WR5$GD_Valued, group=WR5$Diversity.f)
oneway.test(GD_Valued ~ Diversity.f, var.equal=FALSE, data=WR5)

GD_Valued_aov <- aov(GD_Valued~Diversity.f, data=WR5)
emmeans(GD_Valued_aov, pairwise ~ Diversity.f)
etaSquared(GD_Valued_aov)

##Effect of Diversity Ideology on Acknowledgment of Group Differences

leveneTest(GD_Acknowledged~Diversity.f, data=WR5)

describeBy(WR5$GD_Acknowledged, group=WR5$Diversity.f)
oneway.test(GD_Acknowledged ~ Diversity.f, var.equal=FALSE, data=WR5)

GD_Acknowledged_aov <- aov(GD_Acknowledged~Diversity.f, data=WR5)
emmeans(GD_Acknowledged_aov, pairwise ~ Diversity.f)
etaSquared(GD_Acknowledged_aov)

# Setting Priors ----------------------------------------------------------

##Identity Threat Multivariate Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR5_CBMC)

IdentityThreat_H0_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

##Identity Threat Multivariate H1 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR5_CBMC, rescor = TRUE)

IdentityThreat_H1_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZNegEmot"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

##Dependent Measures Univariate H0 Model (Weakly Informative)

get_prior(ZPRS ~ 1, data = WR5_CBMC)

DV_H0_Priors <- set_prior("normal(0,1)", class = "Intercept")

##Dependent Measures Univariate H1 Model (Weakly Informative)

get_prior(ZPRS ~ Diversity.f, data = WR5_CBMC)

DV_H1_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "Diversity.f"),
                  set_prior("normal(0,1)", class = "Intercept"))






# Effect of Diversity Ideology (Colorblind versus Multicultural) on Whites Included (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_CBMC_H0_Model <- brm(ZWhites_Included ~ 1, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 147885761)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_CBMC_H1_Model <- brm(ZWhites_Included ~ Diversity.f, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 603994695)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(WhitesIncluded_CBMC_H0_Model)
summary(WhitesIncluded_CBMC_H1_Model)

##Model Fit via LOO Cross-Validation

WhitesIncluded_CBMC_H0_Model_LOOCV <- LOO(WhitesIncluded_CBMC_H0_Model)
WhitesIncluded_CBMC_H1_Model_LOOCV <- LOO(WhitesIncluded_CBMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(WhitesIncluded_CBMC_H1_Model)

###Effect Sizes

bayes_R2(WhitesIncluded_CBMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(WhitesIncluded_CBMC_H0_Model, WhitesIncluded_CBMC_H1_Model)

##Storing Posteriors

WhitesIncluded_CBMC_H0_Study5_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_CBMC_H0_Model))
WhitesIncluded_CBMC_H1_Study5_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_CBMC_H1_Model))







# Effect of Diversity Ideology (Colorblind versus Multicultural) on Whites Valued (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
WhitesValued_CBMC_H0_Model <- brm(ZWhites_Valued ~ 1, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 138709195)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
WhitesValued_CBMC_H1_Model <- brm(ZWhites_Valued ~ Diversity.f, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 266134877)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(WhitesValued_CBMC_H0_Model)
summary(WhitesValued_CBMC_H1_Model)

##Model Fit via LOO Cross-Validation

WhitesValued_CBMC_H0_Model_LOOCV <- LOO(WhitesValued_CBMC_H0_Model)
WhitesValued_CBMC_H1_Model_LOOCV <- LOO(WhitesValued_CBMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(WhitesValued_CBMC_H1_Model)

###Effect Sizes

bayes_R2(WhitesValued_CBMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(WhitesValued_CBMC_H0_Model, WhitesValued_CBMC_H1_Model)

##Storing Posteriors

WhitesValued_CBMC_H0_Study5_Posteriors <- as.data.frame(posterior_samples(WhitesValued_CBMC_H0_Model))
WhitesValued_CBMC_H1_Study5_Posteriors <- as.data.frame(posterior_samples(WhitesValued_CBMC_H1_Model))







# Effect of Diversity Ideology (Colorblind versus Multicultural) on Minorities Valued (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
MinoritiesValued_CBMC_H0_Model <- brm(ZMinorities_Valued ~ 1, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 857162470)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
MinoritiesValued_CBMC_H1_Model <- brm(ZMinorities_Valued ~ Diversity.f, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 498114324)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(MinoritiesValued_CBMC_H0_Model)
summary(MinoritiesValued_CBMC_H1_Model)

##Model Fit via LOO Cross-Validation

MinoritiesValued_CBMC_H0_Model_LOOCV <- LOO(MinoritiesValued_CBMC_H0_Model)
MinoritiesValued_CBMC_H1_Model_LOOCV <- LOO(MinoritiesValued_CBMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(MinoritiesValued_CBMC_H1_Model)

###Effect Sizes

bayes_R2(MinoritiesValued_CBMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(MinoritiesValued_CBMC_H0_Model, MinoritiesValued_CBMC_H1_Model)

##Storing Posteriors

MinoritiesValued_CBMC_H0_Study5_Posteriors <- as.data.frame(posterior_samples(MinoritiesValued_CBMC_H0_Model))
MinoritiesValued_CBMC_H1_Study5_Posteriors <- as.data.frame(posterior_samples(MinoritiesValued_CBMC_H1_Model))
# Effect of Diversity Ideology (Colorblind versus Multicultural) on Identity Threat (Multivariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMC_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR5_CBMC, chains = 4, cores = 2,
                               save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H0_Priors, seed = 392649837)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMC_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR5_CBMC, chains = 4, cores = 2,
                               save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H1_Priors, seed = 4029297)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(IdentityThreat_CBMC_H0_Model)
summary(IdentityThreat_CBMC_H1_Model)

##Model Fit via LOO Cross-Validation

IdentityThreat_CBMC_H0_Model_LOOCV <- LOO(IdentityThreat_CBMC_H0_Model)
IdentityThreat_CBMC_H1_Model_LOOCV <- LOO(IdentityThreat_CBMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IdentityThreat_CBMC_H1_Model)

###Effect Sizes

bayes_R2(IdentityThreat_CBMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(IdentityThreat_CBMC_H0_Model, IdentityThreat_CBMC_H1_Model)

##Storing Posteriors

IdentityThreat_CBMC_H0_Study5_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMC_H0_Model))
IdentityThreat_CBMC_H1_Study5_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMC_H1_Model))

# Effect of Diversity Ideology (Colorblind versus Multicultural) on Career Opportunities (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
PRS_CBMC_H0_Model <- brm(ZPRS ~ 1, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 781651830)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
PRS_CBMC_H1_Model <- brm(ZPRS ~ Diversity.f, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 745285706)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(PRS_CBMC_H0_Model)
summary(PRS_CBMC_H1_Model)

##Model Fit via LOO Cross-Validation

PRS_CBMC_H0_Model_LOOCV <- LOO(PRS_CBMC_H0_Model)
PRS_CBMC_H1_Model_LOOCV <- LOO(PRS_CBMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(PRS_CBMC_H1_Model)

###Effect Sizes

bayes_R2(PRS_CBMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(PRS_CBMC_H0_Model, PRS_CBMC_H1_Model)

##Storing Posteriors

PRS_CBMC_H0_Study5_Posteriors <- as.data.frame(posterior_samples(PRS_CBMC_H0_Model))
PRS_CBMC_H1_Study5_Posteriors <- as.data.frame(posterior_samples(PRS_CBMC_H1_Model))







# Effect of Diversity Ideology (Colorblind versus Multicultural) on Compassionate Goals (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
CG_CBMC_H0_Model <- brm(ZCG ~ 1, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 275144063)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
CG_CBMC_H1_Model <- brm(ZCG ~ Diversity.f, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 210358056)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(CG_CBMC_H0_Model)
summary(CG_CBMC_H1_Model)

##Model Fit via LOO Cross-Validation

CG_CBMC_H0_Model_LOOCV <- LOO(CG_CBMC_H0_Model)
CG_CBMC_H1_Model_LOOCV <- LOO(CG_CBMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(CG_CBMC_H1_Model)

###Effect Sizes

bayes_R2(CG_CBMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(CG_CBMC_H0_Model, CG_CBMC_H1_Model)

##Storing Posteriors

CG_CBMC_H0_Study5_Posteriors <- as.data.frame(posterior_samples(CG_CBMC_H0_Model))
CG_CBMC_H1_Study5_Posteriors <- as.data.frame(posterior_samples(CG_CBMC_H1_Model))
# Effect of Diversity Ideology (Colorblind versus Multicultural) on Self-Image Goals (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
SI_CBMC_H0_Model <- brm(ZSI ~ 1, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 385403286)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
SI_CBMC_H1_Model <- brm(ZSI ~ Diversity.f, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 446860095)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(SI_CBMC_H0_Model)
summary(SI_CBMC_H1_Model)

##Model Fit via LOO Cross-Validation

SI_CBMC_H0_Model_LOOCV <- LOO(SI_CBMC_H0_Model)
SI_CBMC_H1_Model_LOOCV <- LOO(SI_CBMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(SI_CBMC_H1_Model)

###Effect Sizes

bayes_R2(SI_CBMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(SI_CBMC_H0_Model, SI_CBMC_H1_Model)

##Storing Posteriors

SI_CBMC_H0_Study5_Posteriors <- as.data.frame(posterior_samples(SI_CBMC_H0_Model))
SI_CBMC_H1_Study5_Posteriors <- as.data.frame(posterior_samples(SI_CBMC_H1_Model))







# Effect of Diversity Ideology (Colorblind versus Multicultural) on Zero-Sum Beliefs (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
ZSB_CBMC_H0_Model <- brm(ZZSB ~ 1, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 539386119)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
ZSB_CBMC_H1_Model <- brm(ZZSB ~ Diversity.f, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 670122575)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(ZSB_CBMC_H0_Model)
summary(ZSB_CBMC_H1_Model)

##Model Fit via LOO Cross-Validation

ZSB_CBMC_H0_Model_LOOCV <- LOO(ZSB_CBMC_H0_Model)
ZSB_CBMC_H1_Model_LOOCV <- LOO(ZSB_CBMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(ZSB_CBMC_H1_Model)

###Effect Sizes

bayes_R2(ZSB_CBMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(ZSB_CBMC_H0_Model, ZSB_CBMC_H1_Model)

##Storing Posteriors

ZSB_CBMC_H0_Study5_Posteriors <- as.data.frame(posterior_samples(ZSB_CBMC_H0_Model))
ZSB_CBMC_H1_Study5_Posteriors <- as.data.frame(posterior_samples(ZSB_CBMC_H1_Model))







# Effect of Diversity Ideology (Colorblind versus Multicultural) on Interpersonal Trust (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IT_CBMC_H0_Model <- brm(ZIT ~ 1, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 693834114)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IT_CBMC_H1_Model <- brm(ZIT ~ Diversity.f, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 3414233345)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(IT_CBMC_H0_Model)
summary(IT_CBMC_H1_Model)

##Model Fit via LOO Cross-Validation

IT_CBMC_H0_Model_LOOCV <- LOO(IT_CBMC_H0_Model)
IT_CBMC_H1_Model_LOOCV <- LOO(IT_CBMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IT_CBMC_H1_Model)

###Effect Sizes

bayes_R2(IT_CBMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(IT_CBMC_H0_Model, IT_CBMC_H1_Model)

##Storing Posteriors

IT_CBMC_H0_Study5_Posteriors <- as.data.frame(posterior_samples(IT_CBMC_H0_Model))
IT_CBMC_H1_Study5_Posteriors <- as.data.frame(posterior_samples(IT_CBMC_H1_Model))







# Effect of Diversity Ideology (Colorblind versus Multicultural) on Warmth (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
Warmth_CBMC_H0_Model <- brm(ZWarmth ~ 1, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 329526649)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
Warmth_CBMC_H1_Model <- brm(ZWarmth ~ Diversity.f, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 5254359)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(Warmth_CBMC_H0_Model)
summary(Warmth_CBMC_H1_Model)

##Model Fit via LOO Cross-Validation

Warmth_CBMC_H0_Model_LOOCV <- LOO(Warmth_CBMC_H0_Model)
Warmth_CBMC_H1_Model_LOOCV <- LOO(Warmth_CBMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(Warmth_CBMC_H1_Model)

###Effect Sizes

bayes_R2(Warmth_CBMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(Warmth_CBMC_H0_Model, Warmth_CBMC_H1_Model)

##Storing Posteriors

Warmth_CBMC_H0_Study5_Posteriors <- as.data.frame(posterior_samples(Warmth_CBMC_H0_Model))
Warmth_CBMC_H1_Study5_Posteriors <- as.data.frame(posterior_samples(Warmth_CBMC_H1_Model))
# Effect of Diversity Ideology (Colorblind versus Multicultural) on Competence (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
Competence_CBMC_H0_Model <- brm(ZCompetence ~ 1, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 246096829)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
Competence_CBMC_H1_Model <- brm(ZCompetence ~ Diversity.f, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 489876881)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(Competence_CBMC_H0_Model)
summary(Competence_CBMC_H1_Model)

##Model Fit via LOO Cross-Validation

Competence_CBMC_H0_Model_LOOCV <- LOO(Competence_CBMC_H0_Model)
Competence_CBMC_H1_Model_LOOCV <- LOO(Competence_CBMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(Competence_CBMC_H1_Model)

###Effect Sizes

bayes_R2(Competence_CBMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(Competence_CBMC_H0_Model, Competence_CBMC_H1_Model)

##Storing Posteriors

Competence_CBMC_H0_Study5_Posteriors <- as.data.frame(posterior_samples(Competence_CBMC_H0_Model))
Competence_CBMC_H1_Study5_Posteriors <- as.data.frame(posterior_samples(Competence_CBMC_H1_Model))







# Effect of Diversity Ideology (Colorblind versus Multicultural) on Behavioral Prejudice (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
BehPrej_CBMC_H0_Model <- brm(ZBeh_Prej ~ 1, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 209867861)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
BehPrej_CBMC_H1_Model <- brm(ZBeh_Prej ~ Diversity.f, data = WR5_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 299368029)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(BehPrej_CBMC_H0_Model)
summary(BehPrej_CBMC_H1_Model)

##Model Fit via LOO Cross-Validation

BehPrej_CBMC_H0_Model_LOOCV <- LOO(BehPrej_CBMC_H0_Model)
BehPrej_CBMC_H1_Model_LOOCV <- LOO(BehPrej_CBMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(BehPrej_CBMC_H1_Model)

###Effect Sizes

bayes_R2(BehPrej_CBMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(BehPrej_CBMC_H0_Model, BehPrej_CBMC_H1_Model)

##Storing Posteriors

BehPrej_CBMC_H0_Study5_Posteriors <- as.data.frame(posterior_samples(BehPrej_CBMC_H0_Model))
BehPrej_CBMC_H1_Study5_Posteriors <- as.data.frame(posterior_samples(BehPrej_CBMC_H1_Model))







# Effect of Diversity Ideology (Multicultural versus All-Inclusive Multicultural) on Whites Included (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_MCAIM_H0_Model <- brm(ZWhites_Included ~ 1, data = WR5_MCAIM, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 415932444)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_MCAIM_H1_Model <- brm(ZWhites_Included ~ Diversity.f, data = WR5_MCAIM, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 344622943)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(WhitesIncluded_MCAIM_H0_Model)
summary(WhitesIncluded_MCAIM_H1_Model)

##Model Fit via LOO Cross-Validation

WhitesIncluded_MCAIM_H0_Model_LOOCV <- LOO(WhitesIncluded_MCAIM_H0_Model)
WhitesIncluded_MCAIM_H1_Model_LOOCV <- LOO(WhitesIncluded_MCAIM_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(WhitesIncluded_MCAIM_H1_Model)

###Effect Sizes

bayes_R2(WhitesIncluded_MCAIM_H1_Model)

###Bayes Factor (BF01)

bayes_factor(WhitesIncluded_MCAIM_H0_Model, WhitesIncluded_MCAIM_H1_Model)

##Storing Posteriors

WhitesIncluded_MCAIM_H0_Study5_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_MCAIM_H0_Model))
WhitesIncluded_MCAIM_H1_Study5_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_MCAIM_H0_Model))







# Effect of Diversity Ideology (Multicultural versus All-Inclusive Multicultural) on Whites Valued (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
WhitesValued_MCAIM_H0_Model <- brm(ZWhites_Valued ~ 1, data = WR5_MCAIM, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 602785021)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
WhitesValued_MCAIM_H1_Model <- brm(ZWhites_Valued ~ Diversity.f, data = WR5_MCAIM, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 231729082)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(WhitesValued_MCAIM_H0_Model)
summary(WhitesValued_MCAIM_H1_Model)

##Model Fit via LOO Cross-Validation

WhitesValued_MCAIM_H0_Model_LOOCV <- LOO(WhitesValued_MCAIM_H0_Model)
WhitesValued_MCAIM_H1_Model_LOOCV <- LOO(WhitesValued_MCAIM_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(WhitesValued_MCAIM_H1_Model)

###Effect Sizes

bayes_R2(WhitesValued_MCAIM_H1_Model)

###Bayes Factor (BF01)

bayes_factor(WhitesValued_MCAIM_H0_Model, WhitesValued_MCAIM_H1_Model)

##Storing Posteriors

WhitesValued_MCAIM_H0_Study5_Posteriors <- as.data.frame(posterior_samples(WhitesValued_MCAIM_H0_Model))
WhitesValued_MCAIM_H1_Study5_Posteriors <- as.data.frame(posterior_samples(WhitesValued_MCAIM_H1_Model))







# Effect of Diversity Ideology (Multicultural versus All-Inclusive Multicultural) on Identity Threat (Multivariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_MCAIM_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR5_MCAIM, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H0_Priors, seed = 812283169)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_MCAIM_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR5_MCAIM, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H1_Priors, seed = 923834569)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(IdentityThreat_MCAIM_H0_Model)
summary(IdentityThreat_MCAIM_H1_Model)

##Model Fit via LOO Cross-Validation

IdentityThreat_MCAIM_H0_Model_LOOCV <- LOO(IdentityThreat_MCAIM_H0_Model)
IdentityThreat_MCAIM_H1_Model_LOOCV <- LOO(IdentityThreat_MCAIM_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IdentityThreat_MCAIM_H1_Model)

###Effect Sizes

bayes_R2(IdentityThreat_MCAIM_H1_Model)

###Bayes Factor (BF01)

bayes_factor(IdentityThreat_MCAIM_H0_Model, IdentityThreat_MCAIM_H1_Model)

##Storing Posteriors

IdentityThreat_MCAIM_H0_Study5_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_MCAIM_H0_Model))
IdentityThreat_MCAIM_H1_Study5_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_MCAIM_H1_Model))

# Zero-Order Correlations -------------------------------------------------

##All Measures

Correlation_Matrix <- matrix(c(WR5$ZGD_Valued,WR5$ZGD_Acknowledged,WR5$ZWhites_Included,WR5$ZWhites_Valued,WR5$ZMinorities_Valued,WR5$ZBECUT,WR5$ZBelong_r,WR5$ZNegEmot,WR5$ZGPE_r,
                               WR5$ZPRS,WR5$ZCG,WR5$ZSI,WR5$ZZSB,WR5$ZIT,WR5$FT_2,WR5$ZBeh_Prej,WR5$ZLEI,WR5$ZNTB),
                                       nrow=SCREENED_ROW_COUNT,
                                       ncol=18)

rcorr(Correlation_Matrix, type = "pearson")

##Group Differences Valued

GD_Valued_Correlation_Matrix <- matrix(c(WR5$GD_Valued,WR5$BECUT,WR5$Belong_r,WR5$NegEmot,WR5$GPE_r),
                                       nrow=SCREENED_ROW_COUNT,
                                       ncol=5)

rcorr(GD_Valued_Correlation_Matrix, type = "pearson")

##Whites Included

Whites_Included_Correlation_Matrix <- matrix(c(WR5$Whites_Included,WR5$BECUT,WR5$Belong_r,WR5$NegEmot,WR5$GPE_r),
                                             nrow=SCREENED_ROW_COUNT,
                                             ncol=5)

rcorr(Whites_Included_Correlation_Matrix, type = "pearson")

##Whites Valued

Whites_Valued_Correlation_Matrix <- matrix(c(WR5$Whites_Valued,WR5$BECUT,WR5$Belong_r,WR5$NegEmot,WR5$GPE_r),
                                             nrow=SCREENED_ROW_COUNT,
                                             ncol=5)

rcorr(Whites_Valued_Correlation_Matrix, type = "pearson")

##Minorities Valued

Minorities_Valued_Correlation_Matrix <- matrix(c(WR5$Minorities_Valued,WR5$BECUT,WR5$Belong_r,WR5$NegEmot,WR5$GPE_r),
                                           nrow=SCREENED_ROW_COUNT,
                                           ncol=5)

rcorr(Minorities_Valued_Correlation_Matrix, type = "pearson")

##Association Between Group Differences Valued and Whites Included

cor.test(WR5$ZGD_Valued,WR5$ZWhites_Included)
cor.test(WR5$ZGD_Valued,WR5$ZWhites_Valued)
cor.test(WR5$ZMinorities_Valued,WR5$ZWhites_Valued)

# Saving Output


