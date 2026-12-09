#Diversity Ideologies & White Resistance
#Study 7 Analysis Script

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

WR7 <- read_spss(file="~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Study 7/WR+DE Study 7 Data File.sav")

##Creating Diversity Factor

WR7$Diversity.f <- as.factor(WR7$Diversity)

contrasts(WR7$Diversity.f) <- contr.treatment(4, base = 2)

##Creating Diversity Dummy Codes

WR7$DiversityCBMC.f <- NA
WR7$DiversityCBMC.f[WR7$Diversity.f == 1] <- -0.5
WR7$DiversityCBMC.f[WR7$Diversity.f == 2] <- 0.5

WR7$DiversityControlMC.f <- NA
WR7$DiversityControlMC.f[WR7$Diversity.f == 4] <- -0.5
WR7$DiversityControlMC.f[WR7$Diversity.f == 2] <- 0.5

WR7$DiversityControlSTO.f <- NA
WR7$DiversityControlSTO.f[WR7$Diversity.f == 4] <- -0.5
WR7$DiversityControlSTO.f[WR7$Diversity.f == 3] <- 0.5

##Subsetting Data for Analyses

WR7_CBMC <- subset(WR7, is.na(WR7$DiversityCBMC.f) == FALSE)
WR7_ControlMC <- subset(WR7, is.na(WR7$DiversityControlMC.f) == FALSE)
WR7_ControlSTO <- subset(WR7, is.na(WR7$DiversityControlSTO.f) == FALSE)

##Creating Predictors

WR7_CBMC$Diversity.f <- as.numeric(WR7_CBMC$Diversity.f)
WR7_CBMC$Diversity.f[WR7_CBMC$Diversity.f == 1] <- -0.5
WR7_CBMC$Diversity.f[WR7_CBMC$Diversity.f == 2] <- 0.5
table(WR7_CBMC$Diversity.f)

WR7_ControlMC$Diversity.f <- as.numeric(WR7_ControlMC$Diversity.f)
WR7_ControlMC$Diversity.f[WR7_ControlMC$Diversity.f == 4] <- -0.5
WR7_ControlMC$Diversity.f[WR7_ControlMC$Diversity.f == 2] <- 0.5
table(WR7_ControlMC$Diversity.f)

WR7_ControlSTO$Diversity.f <- as.numeric(WR7_ControlSTO$Diversity.f)
WR7_ControlSTO$Diversity.f[WR7_ControlSTO$Diversity.f == 4] <- -0.5
WR7_ControlSTO$Diversity.f[WR7_ControlSTO$Diversity.f == 3] <- 0.5
table(WR7_ControlSTO$Diversity.f)

# Assessing Data Quality --------------------------------------------------

##Excluding Participants Based on Race

WR7 <- subset(WR7, WR7$Race == 8)

##Checking Differential Attrition by Condition

table(WR7$ATT1_Check)
chisq.test(WR7$ATT1_Check, WR7$Diversity.f)

table(WR7$MC4_Check)
chisq.test(WR7$MC4_Check, WR7$Diversity.f)

table(WR7$MC5_Check)
chisq.test(WR7$MC5_Check, WR7$Diversity.f)

table(WR7$MC6_Check)
chisq.test(WR7$MC6_Check, WR7$Diversity.f)

##Checking Whether Checks Affected Manipulations

summary(aov(GD_Valued~Master_Outlier*Diversity.f, data=WR7))
summary(aov(GD_Acknowledged~Master_Outlier*Diversity.f, data=WR7))

# Manipulation Checks -----------------------------------------------------

##Effect of Diversity Ideology on Value of Group Differences

leveneTest(GD_Valued~Diversity.f, data=WR7)
describeBy(WR7$GD_Valued, group=WR7$Diversity.f)
oneway.test(GD_Valued~Diversity.f, data=WR7)

GD_Valued_aov <- aov(GD_Valued~Diversity.f, data=WR7)
emmeans(GD_Valued_aov, pairwise~Diversity.f)
etaSquared(GD_Valued_aov)

##Effect of Diversity Ideology on Acknowledgment of Group Differences

leveneTest(GD_Acknowledged~Diversity.f, data=WR7)
describeBy(WR7$GD_Acknowledged, group=WR7$Diversity.f)
oneway.test(GD_Acknowledged~Diversity.f, data=WR7)

GD_Acknowledged_aov <- aov(GD_Acknowledged~Diversity.f, data=WR7)
emmeans(GD_Acknowledged_aov, pairwise~Diversity.f)
etaSquared(GD_Acknowledged_aov)

# Checking Homogeneity of Variance -------------------------------------

leveneTest(BECUT~Diversity.f, data=WR7)
describeBy(WR7$BECUT, group=WR7$Diversity.f)

leveneTest(Belong_r~Diversity.f, data=WR7)
describeBy(WR7$Belong_r, group=WR7$Diversity.f)

leveneTest(IA~Diversity.f, data=WR7)
describeBy(WR7$IA, group=WR7$Diversity.f)

leveneTest(GPE_r~Diversity.f, data=WR7)
describeBy(WR7$GPE_r, group=WR7$Diversity.f)

leveneTest(PRS~Diversity.f, data=WR7)
describeBy(WR7$PRS, group=WR7$Diversity.f)

leveneTest(CG~Diversity.f, data=WR7)
describeBy(WR7$CG, group=WR7$Diversity.f)

leveneTest(SI~Diversity.f, data=WR7)
describeBy(WR7$SI, group=WR7$Diversity.f)

leveneTest(IT~Diversity.f, data=WR7)
describeBy(WR7$IT, group=WR7$Diversity.f)

leveneTest(Prej_2~Diversity.f, data=WR7)
describeBy(WR7$Prej_2, group=WR7$Diversity.f)

leveneTest(Prej~Diversity.f, data=WR7)
describeBy(WR7$Prej, group=WR7$Diversity.f)

leveneTest(Whites_Included~Diversity.f, data=WR7)
describeBy(WR7$Whites_Included, group=WR7$Diversity.f)

leveneTest(Whites_Valued~Diversity.f, data=WR7)
describeBy(WR7$Whites_Valued, group=WR7$Diversity.f)

leveneTest(Minorities_Valued~Diversity.f, data=WR7)
describeBy(WR7$Minorities_Valued, group=WR7$Diversity.f)

# Setting Priors ----------------------------------------------------------

##Identity Threat Multivariate Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR7_CBMC)

IdentityThreat_H0_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

##Identity Threat Multivariate H1 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR7_CBMC, rescor = TRUE)

IdentityThreat_H1_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZNegEmot"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

##Dependent Measures Univariate H0 Model (Weakly Informative)

get_prior(ZPRS ~ 1, data = WR7_CBMC)

DV_H0_Priors <- set_prior("normal(0,1)", class = "Intercept")

##Dependent Measures Univariate H1 Model (Weakly Informative)

get_prior(ZPRS ~ Diversity.f, data = WR7_CBMC)

DV_H1_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "Diversity.f"),
                  set_prior("normal(0,1)", class = "Intercept"))






# Effect of Diversity Ideology (Colorblind versus Multicultural) on Identity Threat (Multivariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMC_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR7_CBMC, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H0_Priors, seed = 928140834)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMC_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR7_CBMC, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H1_Priors, seed = 242635730)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(IdentityThreat_CBMC_H0_Model)
summary(IdentityThreat_CBMC_H1_Model)

##Model Fit via LOO Cross-Validation

IdentityThreat_CBMC_H0_Model_LOOCV <- LOO(IdentityThreat_CBMC_H0_Model, reloo = TRUE)
IdentityThreat_CBMC_H1_Model_LOOCV <- LOO(IdentityThreat_CBMC_H1_Model, reloo = TRUE)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IdentityThreat_CBMC_H1_Model)

###Effect Sizes

bayes_R2(IdentityThreat_CBMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(IdentityThreat_CBMC_H0_Model, IdentityThreat_CBMC_H1_Model)

##Storing Posteriors

IdentityThreat_CBMC_H0_Study7_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMC_H0_Model))
IdentityThreat_CBMC_H1_Study7_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMC_H1_Model))

# Effect of Diversity Ideology (Colorblind versus Multicultural) on Career Opportunities (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
PRS_CBMC_H0_Model <- brm(ZPRS ~ 1, data = WR7_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 446928777)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
PRS_CBMC_H1_Model <- brm(ZPRS ~ Diversity.f, data = WR7_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 953477155)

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

PRS_CBMC_H0_Study7_Posteriors <- as.data.frame(posterior_samples(PRS_CBMC_H0_Model))
PRS_CBMC_H1_Study7_Posteriors <- as.data.frame(posterior_samples(PRS_CBMC_H1_Model))







# Effect of Diversity Ideology (Colorblind versus Multicultural) on Compassionate Goals (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
CG_CBMC_H0_Model <- brm(ZCG ~ 1, data = WR7_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 72047924)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
CG_CBMC_H1_Model <- brm(ZCG ~ Diversity.f, data = WR7_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 47102010)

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

CG_CBMC_H0_Study7_Posteriors <- as.data.frame(posterior_samples(CG_CBMC_H0_Model))
CG_CBMC_H1_Study7_Posteriors <- as.data.frame(posterior_samples(CG_CBMC_H1_Model))










# Effect of Diversity Ideology (Colorblind versus Multicultural) on Self-Image Goals (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
SI_CBMC_H0_Model <- brm(ZSI ~ 1, data = WR7_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 427326069)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
SI_CBMC_H1_Model <- brm(ZSI ~ Diversity.f, data = WR7_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 177965850)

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

SI_CBMC_H0_Study7_Posteriors <- as.data.frame(posterior_samples(SI_CBMC_H0_Model))
SI_CBMC_H1_Study7_Posteriors <- as.data.frame(posterior_samples(SI_CBMC_H1_Model))







# Effect of Diversity Ideology (Colorblind versus Multicultural) on Interpersonal Trust (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IT_CBMC_H0_Model <- brm(ZIT ~ 1, data = WR7_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 8011631450)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IT_CBMC_H1_Model <- brm(ZIT ~ Diversity.f, data = WR7_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 108936332)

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

IT_CBMC_H0_Study7_Posteriors <- as.data.frame(posterior_samples(IT_CBMC_H0_Model))
IT_CBMC_H1_Study7_Posteriors <- as.data.frame(posterior_samples(IT_CBMC_H1_Model))







# Effect of Diversity Ideology (Colorblind versus Multicultural) on Affective Prejudice (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
AffPrej_CBMC_H0_Model <- brm(ZB_Prej ~ 1, data = WR7_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 588154140)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
AffPrej_CBMC_H1_Model <- brm(ZB_Prej ~ Diversity.f, data = WR7_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 669660927)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(AffPrej_CBMC_H0_Model)
summary(AffPrej_CBMC_H1_Model)

##Model Fit via LOO Cross-Validation

AffPrej_CBMC_H0_Model_LOOCV <- LOO(AffPrej_CBMC_H0_Model)
AffPrej_CBMC_H1_Model_LOOCV <- LOO(AffPrej_CBMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(AffPrej_CBMC_H1_Model)

###Effect Sizes

bayes_R2(AffPrej_CBMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(AffPrej_CBMC_H0_Model, AffPrej_CBMC_H1_Model)

##Storing Posteriors

AffPrej_CBMC_H0_Study7_Posteriors <- as.data.frame(posterior_samples(AffPrej_CBMC_H0_Model))
AffPrej_CBMC_H1_Study7_Posteriors <- as.data.frame(posterior_samples(AffPrej_CBMC_H1_Model))







# Effect of Diversity Ideology (Colorblind versus Multicultural) on Behavioral Prejudice (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
BehPrej_CBMC_H0_Model <- brm(ZBeh_Prej ~ 1, data = WR7_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 622970602)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
BehPrej_CBMC_H1_Model <- brm(ZBeh_Prej ~ Diversity.f, data = WR7_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 257416965)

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

BehPrej_CBMC_H0_Study7_Posteriors <- as.data.frame(posterior_samples(BehPrej_CBMC_H0_Model))
BehPrej_CBMC_H1_Study7_Posteriors <- as.data.frame(posterior_samples(BehPrej_CBMC_H1_Model))







# Effect of Diversity Ideology (Colorblind versus Multicultural) on Whites Included (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_CBMC_H0_Model <- brm(ZWhites_Included ~ 1, data = WR7_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 833861602)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_CBMC_H1_Model <- brm(ZWhites_Included ~ Diversity.f, data = WR7_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 856630694)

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

WhitesIncluded_CBMC_H0_Study7_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_CBMC_H0_Model))
WhitesIncluded_CBMC_H1_Study7_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_CBMC_H1_Model))







# Effect of Diversity Ideology (Colorblind versus Multicultural) on Whites Valued (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
WhitesValued_CBMC_H0_Model <- brm(ZWhites_Valued ~ 1, data = WR7_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 730474779)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
WhitesValued_CBMC_H1_Model <- brm(ZWhites_Valued ~ Diversity.f, data = WR7_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 527228984)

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

WhitesValued_CBMC_H0_Study7_Posteriors <- as.data.frame(posterior_samples(WhitesValued_CBMC_H0_Model))
WhitesValued_CBMC_H1_Study7_Posteriors <- as.data.frame(posterior_samples(WhitesValued_CBMC_H1_Model))







# Effect of Diversity Ideology (Colorblind versus Multicultural) on Minorities Valued (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
MinoritiesValued_CBMC_H0_Model <- brm(ZMinorities_Valued ~ 1, data = WR7_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 810718900)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
MinoritiesValued_CBMC_H1_Model <- brm(ZMinorities_Valued ~ Diversity.f, data = WR7_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 3714105522)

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

MinoritiesValued_CBMC_H0_Study7_Posteriors <- as.data.frame(posterior_samples(MinoritiesValued_CBMC_H0_Model))
MinoritiesValued_CBMC_H1_Study7_Posteriors <- as.data.frame(posterior_samples(MinoritiesValued_CBMC_H1_Model))
# Effect of Diversity Ideology (Control versus Multicultural) on Identity Threat (Multivariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_ControlMC_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR7_ControlMC, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H0_Priors, seed = 173860505)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_ControlMC_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR7_ControlMC, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H1_Priors, seed = 310324862)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(IdentityThreat_ControlMC_H0_Model)
summary(IdentityThreat_ControlMC_H1_Model)

##Model Fit via LOO Cross-Validation

IdentityThreat_ControlMC_H0_Model_LOOCV <- LOO(IdentityThreat_ControlMC_H0_Model)
IdentityThreat_ControlMC_H1_Model_LOOCV <- LOO(IdentityThreat_ControlMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IdentityThreat_ControlMC_H1_Model)

###Effect Sizes

bayes_R2(IdentityThreat_ControlMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(IdentityThreat_ControlMC_H0_Model, IdentityThreat_ControlMC_H1_Model)

##Storing Posteriors

IdentityThreat_ControlMC_H0_Study7_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_ControlMC_H0_Model))
IdentityThreat_ControlMC_H1_Study7_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_ControlMC_H1_Model))


# Effect of Diversity Ideology (Control versus Status Threat Control) on Identity Threat (Multivariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_ControlSTO_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR7_ControlSTO, chains = 4, cores = 2,
                                         save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H0_Priors, seed = 240286280)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_ControlSTO_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR7_ControlSTO, chains = 4, cores = 2,
                                         save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H1_Priors, seed = 239332631)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(IdentityThreat_ControlSTO_H0_Model)
summary(IdentityThreat_ControlSTO_H1_Model)

##Model Fit via LOO Cross-Validation

IdentityThreat_ControlSTO_H0_Model_LOOCV <- LOO(IdentityThreat_ControlSTO_H0_Model, reloo = TRUE)
IdentityThreat_ControlSTO_H1_Model_LOOCV <- LOO(IdentityThreat_ControlSTO_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IdentityThreat_ControlSTO_H1_Model)

###Effect Sizes

bayes_R2(IdentityThreat_ControlSTO_H1_Model)

###Bayes Factor (BF01)

bayes_factor(IdentityThreat_ControlSTO_H0_Model, IdentityThreat_ControlSTO_H1_Model)

##Storing Posteriors

IdentityThreat_ControlSTO_H0_Study7_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_ControlSTO_H0_Model))
IdentityThreat_ControlSTO_H1_Study7_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_ControlSTO_H1_Model))

# Zero-Order Correlations -------------------------------------------------

##Group Differences Valued

GD_Valued_Correlation_Matrix <- matrix(c(WR7$GD_Valued,WR7$BECUT,WR7$Belong_r,WR7$NegEmot,WR7$GPE_r,WR7$PRS,WR7$ZCG,WR7$ZSI,WR7$ZIT,WR7$ZB_Prej,WR7$ZBeh_Prej),
                                       nrow=SCREENED_ROW_COUNT,
                                       ncol=11)

rcorr(GD_Valued_Correlation_Matrix, type = "pearson")

##Group Differences Acknowledged

GD_Acknowledged_Correlation_Matrix <- matrix(c(WR7$GD_Acknowledged,WR7$BECUT,WR7$Belong_r,WR7$NegEmot,WR7$GPE_r,WR7$PRS,WR7$ZCG,WR7$ZSI,WR7$ZIT,WR7$ZB_Prej,WR7$ZBeh_Prej),
                                       nrow=SCREENED_ROW_COUNT,
                                       ncol=11)

rcorr(GD_Acknowledged_Correlation_Matrix, type = "pearson")

##Whites Included

Whites_Included_Correlation_Matrix <- matrix(c(WR7$Whites_Included,WR7$BECUT,WR7$Belong_r,WR7$NegEmot,WR7$GPE_r,WR7$PRS,WR7$ZCG,WR7$ZSI,WR7$ZIT,WR7$ZB_Prej,WR7$ZBeh_Prej),
                                             nrow=SCREENED_ROW_COUNT,
                                             ncol=11)

rcorr(Whites_Included_Correlation_Matrix, type = "pearson")





# Saving Output


