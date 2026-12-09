#Diversity Ideologies & White Resistance
#Study 6 Analysis Script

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

WR6p <- read_spss(file="~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Study 6p/WR+DE Study 6p Data File.sav")

##Creating Diversity Factor

WR6p$Diversity.f <- as.factor(WR6p$Diversity)

contrasts(WR6p$Diversity.f) <- contr.treatment(4, base = 2)

##Creating Diversity Dummy Codes

WR6p$DiversityCBMC.f <- NA
WR6p$DiversityCBMC.f[WR6p$Diversity.f == 1] <- -0.5
WR6p$DiversityCBMC.f[WR6p$Diversity.f == 2] <- 0.5

WR6p$DiversityMCAIM.f <- NA
WR6p$DiversityMCAIM.f[WR6p$Diversity.f == 2] <- -0.5
WR6p$DiversityMCAIM.f[WR6p$Diversity.f == 3] <- 0.5

WR6p$DiversityMCEMC.f <- NA
WR6p$DiversityMCEMC.f[WR6p$Diversity.f == 2] <- -0.5
WR6p$DiversityMCEMC.f[WR6p$Diversity.f == 4] <- 0.5

WR6p$DiversityCBEMC.f <- NA
WR6p$DiversityCBEMC.f[WR6p$Diversity.f == 1] <- -0.5
WR6p$DiversityCBEMC.f[WR6p$Diversity.f == 4] <- 0.5

##Subsetting Data for Analyses

WR6p_CBMC <- subset(WR6p, is.na(WR6p$DiversityCBMC.f) == FALSE)
WR6p_MCAIM <- subset(WR6p, is.na(WR6p$DiversityMCAIM.f) == FALSE)
WR6p_MCEMC <- subset(WR6p, is.na(WR6p$DiversityMCEMC.f) == FALSE)
WR6p_CBEMC <- subset(WR6p, is.na(WR6p$DiversityCBEMC.f) == FALSE)

##Creating Predictors

WR6p_CBMC$Diversity.f <- as.numeric(WR6p_CBMC$Diversity.f)
WR6p_CBMC$Diversity.f[WR6p_CBMC$Diversity.f == 1] <- -0.5
WR6p_CBMC$Diversity.f[WR6p_CBMC$Diversity.f == 2] <- 0.5
table(WR6p_CBMC$Diversity.f)

WR6p_MCAIM$Diversity.f <- as.numeric(WR6p_MCAIM$Diversity.f)
WR6p_MCAIM$Diversity.f[WR6p_MCAIM$Diversity.f == 2] <- -0.5
WR6p_MCAIM$Diversity.f[WR6p_MCAIM$Diversity.f == 4] <- 0.5
table(WR6p_MCAIM$Diversity.f)

WR6p_MCEMC$Diversity.f <- as.numeric(WR6p_MCEMC$Diversity.f)
WR6p_MCEMC$Diversity.f[WR6p_MCEMC$Diversity.f == 2] <- -0.5
WR6p_MCEMC$Diversity.f[WR6p_MCEMC$Diversity.f == 4] <- 0.5
table(WR6p_MCEMC$Diversity.f)

WR6p_CBEMC$Diversity.f <- as.numeric(WR6p_CBEMC$Diversity.f)
WR6p_CBEMC$Diversity.f[WR6p_CBEMC$Diversity.f == 1] <- -0.5
WR6p_CBEMC$Diversity.f[WR6p_CBEMC$Diversity.f == 4] <- 0.5
table(WR6p_CBEMC$Diversity.f)

# Assessing Data Quality --------------------------------------------------

##Excluding Participants Based on Race

WR6p <- subset(WR6p, WR6p$Race == 8)

# Manipulation Checks -----------------------------------------------------

##Homogeneity of Variance Tests

leveneTest(GD_Valued~Diversity.f, data=WR6p)
leveneTest(GD_Acknowledged~Diversity.f, data=WR6p)
leveneTest(Whites_Included~Diversity.f, data=WR6p)
leveneTest(Whites_Valued~Diversity.f, data=WR6p)
leveneTest(Minorities_Valued~Diversity.f, data=WR6p)

##Effect of Diversity Ideology on Value of Group Differences

describeBy(WR6p$GD_Valued, group=WR6p$Diversity.f)

oneway.test(GD_Valued ~ Diversity.f, var.equal=FALSE, data=WR6p)
GD_Valued_aov <- aov(GD_Valued~Diversity.f, data=WR6p)

emmeans(GD_Valued_aov, pairwise ~ Diversity.f)
etaSquared(GD_Valued_aov)

##Effect of Diversity Ideology on Acknowledgment of Group Differences

describeBy(WR6p$GD_Acknowledged, group=WR6p$Diversity.f)

oneway.test(GD_Acknowledged ~ Diversity.f, var.equal=FALSE, data=WR6p)
GD_Acknowledged_aov <- aov(GD_Acknowledged~Diversity.f, data=WR6p)

emmeans(GD_Acknowledged_aov, pairwise ~ Diversity.f)
etaSquared(GD_Acknowledged_aov)

##Effect of Diversity Ideology on Whites Included

describeBy(WR6p$Whites_Included, group=WR6p$Diversity.f)

oneway.test(Whites_Included ~ Diversity.f, var.equal=FALSE, data=WR6p)
Whites_Included_aov <- aov(Whites_Included~Diversity.f, data=WR6p)

emmeans(Whites_Included_aov, pairwise ~ Diversity.f)
etaSquared(Whites_Included_aov)

##Effect of Diversity Ideology on Whites Valued

describeBy(WR6p$Whites_Valued, group=WR6p$Diversity.f)

oneway.test(Whites_Valued ~ Diversity.f, var.equal=FALSE, data=WR6p)
Whites_Valued_aov <- aov(Whites_Valued~Diversity.f, data=WR6p)

emmeans(Whites_Valued_aov, pairwise ~ Diversity.f)
etaSquared(Whites_Valued_aov)

##Effect of Diversity Ideology on Minorities Valued

describeBy(WR6p$Minorities_Valued, group=WR6p$Diversity.f)

Minorities_Valued_aov <- aov(Minorities_Valued~Diversity.f, data=WR6p)
summary(Minorities_Valued_aov)

emmeans(Minorities_Valued_aov, pairwise ~ Diversity.f)
etaSquared(Minorities_Valued_aov)


# Checking Homogeneity of Variance -------------------------------------

leveneTest(BECUT~Diversity.f, data=WR6p)
describeBy(WR6p$BECUT, group=WR6p$Diversity.f)

leveneTest(Belong~Diversity.f, data=WR6p)
describeBy(WR6p$Belong, group=WR6p$Diversity.f)

leveneTest(IA~Diversity.f, data=WR6p)
describeBy(WR6p$IA, group=WR6p$Diversity.f)

leveneTest(PRS~Diversity.f, data=WR6p)
describeBy(WR6p$PRS, group=WR6p$Diversity.f)



# Setting Priors ----------------------------------------------------------

##Identity Threat Multivariate Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot) ~ 1, data = WR6p_CBMC)

IdentityThreat_H0_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

##Identity Threat Multivariate H1 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot) ~ Diversity.f, data = WR6p_CBMC, rescor = TRUE)

IdentityThreat_H1_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZNegEmot"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

##Dependent Measures Univariate H0 Model (Weakly Informative)

get_prior(ZPRS ~ 1, data = WR6p_CBMC)

DV_H0_Priors <- set_prior("normal(0,1)", class = "Intercept")

##Dependent Measures Univariate H1 Model (Weakly Informative)

get_prior(ZPRS ~ Diversity.f, data = WR6p_CBMC)

DV_H1_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "Diversity.f"),
                  set_prior("normal(0,1)", class = "Intercept"))






# Effect of Diversity Ideology (Colorblind versus Multicultural) on Identity Threat (Multivariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMC_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot) ~ 1, data = WR6p_CBMC, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H0_Priors, seed = 921097459)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMC_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot) ~ Diversity.f, data = WR6p_CBMC, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H1_Priors, seed = 998379773)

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

IdentityThreat_CBMC_H0_Study6p_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMC_H0_Model))
IdentityThreat_CBMC_H1_Study6p_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMC_H1_Model))

# Effect of Diversity Ideology (Colorblind versus Multicultural) on Career Opportunities (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
PRS_CBMC_H0_Model <- brm(ZPRS ~ 1, data = WR6p_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 659724339)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
PRS_CBMC_H1_Model <- brm(ZPRS ~ Diversity.f, data = WR6p_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 9848098693)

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

PRS_CBMC_H0_Study6p_Posteriors <- as.data.frame(posterior_samples(PRS_CBMC_H0_Model))
PRS_CBMC_H1_Study6p_Posteriors <- as.data.frame(posterior_samples(PRS_CBMC_H1_Model))







# Effect of Diversity Ideology (Multicultural versus All-Inclusive Multicultural) on Identity Threat (Multivariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_MCAIM_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot) ~ 1, data = WR6p_MCAIM, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H0_Priors, seed = 522120274)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_MCAIM_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot) ~ Diversity.f, data = WR6p_MCAIM, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H1_Priors, seed = 761352717)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(IdentityThreat_MCAIM_H0_Model)
summary(IdentityThreat_MCAIM_H1_Model)

##Model Fit via LOO Cross-Validation

IdentityThreat_MCAIM_H0_Model_LOOCV <- LOO(IdentityThreat_MCAIM_H0_Model)
IdentityThreat_MCAIM_H1_Model_LOOCV <- LOO(IdentityThreat_MCAIM_H1_Model, reloo = TRUE)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IdentityThreat_MCAIM_H1_Model)

###Effect Sizes

bayes_R2(IdentityThreat_MCAIM_H1_Model)

###Bayes Factor (BF01)

bayes_factor(IdentityThreat_MCAIM_H0_Model, IdentityThreat_MCAIM_H1_Model)

##Storing Posteriors

IdentityThreat_MCAIM_H0_Study6p_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_MCAIM_H0_Model))
IdentityThreat_MCAIM_H1_Study6p_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_MCAIM_H1_Model))






# Effect of Diversity Ideology (Multicultural versus All-Inclusive Multicultural) on Career Opportunities (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
PRS_MCAIM_H0_Model <- brm(ZPRS ~ 1, data = WR6p_MCAIM, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 242497760)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
PRS_MCAIM_H1_Model <- brm(ZPRS ~ Diversity.f, data = WR6p_MCAIM, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 701485873)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(PRS_MCAIM_H0_Model)
summary(PRS_MCAIM_H1_Model)

##Model Fit via LOO Cross-Validation

PRS_MCAIM_H0_Model_LOOCV <- LOO(PRS_MCAIM_H0_Model)
PRS_MCAIM_H1_Model_LOOCV <- LOO(PRS_MCAIM_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(PRS_MCAIM_H1_Model)

###Effect Sizes

bayes_R2(PRS_MCAIM_H1_Model)

###Bayes Factor (BF01)

bayes_factor(PRS_MCAIM_H0_Model, PRS_MCAIM_H1_Model)

##Storing Posteriors

PRS_MCAIM_H0_Study6p_Posteriors <- as.data.frame(posterior_samples(PRS_MCAIM_H0_Model))
PRS_MCAIM_H1_Study6p_Posteriors <- as.data.frame(posterior_samples(PRS_MCAIM_H1_Model))







# Effect of Diversity Ideology (Multicultural versus All-Inclusive Multicultural) on Whites Included (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_MCAIM_H0_Model <- brm(ZWhites_Included ~ 1, data = WR6p_MCAIM, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 814519971)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_MCAIM_H1_Model <- brm(ZWhites_Included ~ Diversity.f, data = WR6p_MCAIM, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 110473408)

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

WhitesIncluded_MCAIM_H0_Study6p_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_MCAIM_H0_Model))
WhitesIncluded_MCAIM_H1_Study6p_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_MCAIM_H1_Model))







# Effect of Diversity Ideology (CMulticultural versus Exclusive Multicultural) on Whites Included (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_MCEMC_H0_Model <- brm(ZWhites_Included ~ 1, data = WR6p_MCEMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 914283473)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_MCEMC_H1_Model <- brm(ZWhites_Included ~ Diversity.f, data = WR6p_MCEMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 315341230)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(WhitesIncluded_MCEMC_H0_Model)
summary(WhitesIncluded_MCEMC_H1_Model)

##Model Fit via LOO Cross-Validation

WhitesIncluded_MCEMC_H0_Model_LOOCV <- LOO(WhitesIncluded_MCEMC_H0_Model)
WhitesIncluded_MCEMC_H1_Model_LOOCV <- LOO(WhitesIncluded_MCEMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(WhitesIncluded_MCEMC_H1_Model)

###Effect Sizes

bayes_R2(WhitesIncluded_MCEMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(WhitesIncluded_MCEMC_H0_Model, WhitesIncluded_MCEMC_H1_Model)

##Storing Posteriors

WhitesIncluded_MCEMC_H0_Study6p_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_MCEMC_H0_Model))
WhitesIncluded_MCEMC_H1_Study6p_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_MCEMC_H1_Model))







# Effect of Diversity Ideology (Multicultural versus Exclusive Multicultural) on Identity Threat (Multivariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_MCEMC_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot) ~ 1, data = WR6p_MCEMC, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H0_Priors, seed = 390213797)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_MCEMC_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot) ~ Diversity.f, data = WR6p_MCEMC, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H1_Priors, seed = 57711224)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(IdentityThreat_MCEMC_H0_Model)
summary(IdentityThreat_MCEMC_H1_Model)

##Model Fit via LOO Cross-Validation

IdentityThreat_MCEMC_H0_Model_LOOCV <- LOO(IdentityThreat_MCEMC_H0_Model)
IdentityThreat_MCEMC_H1_Model_LOOCV <- LOO(IdentityThreat_MCEMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IdentityThreat_MCEMC_H1_Model)

###Effect Sizes

bayes_R2(IdentityThreat_MCEMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(IdentityThreat_MCEMC_H0_Model, IdentityThreat_MCEMC_H1_Model)

##Storing Posteriors

IdentityThreat_MCEMC_H0_Study6p_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_MCEMC_H0_Model))
IdentityThreat_MCEMC_H1_Study6p_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_MCEMC_H1_Model))

# Effect of Diversity Ideology (CMulticultural versus Exclusive Multicultural) on Career Opportunities (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
PRS_MCEMC_H0_Model <- brm(ZPRS ~ 1, data = WR6p_MCEMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 934240616)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
PRS_MCEMC_H1_Model <- brm(ZPRS ~ Diversity.f, data = WR6p_MCEMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 646592800)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(PRS_MCEMC_H0_Model)
summary(PRS_MCEMC_H1_Model)

##Model Fit via LOO Cross-Validation

PRS_MCEMC_H0_Model_LOOCV <- LOO(PRS_MCEMC_H0_Model)
PRS_MCEMC_H1_Model_LOOCV <- LOO(PRS_MCEMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(PRS_MCEMC_H1_Model)

###Effect Sizes

bayes_R2(PRS_MCEMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(PRS_MCEMC_H0_Model, PRS_MCEMC_H1_Model)

##Storing Posteriors

PRS_MCEMC_H0_Study6p_Posteriors <- as.data.frame(posterior_samples(PRS_MCEMC_H0_Model))
PRS_MCEMC_H1_Study6p_Posteriors <- as.data.frame(posterior_samples(PRS_MCEMC_H1_Model))







# Effect of Diversity Ideology (Colorblind versus Exclusive Multicultural) on Identity Threat (Multivariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBEMC_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot) ~ 1, data = WR6p_MCEMC, chains = 4, cores = 2,
                                     save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H0_Priors, seed = 739970589)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBEMC_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot) ~ Diversity.f, data = WR6p_MCEMC, chains = 4, cores = 2,
                                     save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H1_Priors, seed = 25774823)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(IdentityThreat_CBEMC_H0_Model)
summary(IdentityThreat_CBEMC_H1_Model)

##Model Fit via LOO Cross-Validation

IdentityThreat_CBEMC_H0_Model_LOOCV <- LOO(IdentityThreat_CBEMC_H0_Model)
IdentityThreat_CBEMC_H1_Model_LOOCV <- LOO(IdentityThreat_CBEMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IdentityThreat_CBEMC_H1_Model)

###Effect Sizes

bayes_R2(IdentityThreat_CBEMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(IdentityThreat_CBEMC_H0_Model, IdentityThreat_CBEMC_H1_Model)

##Storing Posteriors

IdentityThreat_CBEMC_H0_Study6p_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBEMC_H0_Model))
IdentityThreat_CBEMC_H1_Study6p_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBEMC_H1_Model))

# Effect of Diversity Ideology (Colorblind versus Exclusive Multicultural) on Career Opportunities (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
PRS_CBEMC_H0_Model <- brm(ZPRS ~ 1, data = WR6p_CBEMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 47244139)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
PRS_CBEMC_H1_Model <- brm(ZPRS ~ Diversity.f, data = WR6p_CBEMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 30696289)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(PRS_CBEMC_H0_Model)
summary(PRS_CBEMC_H1_Model)

##Model Fit via LOO Cross-Validation

PRS_CBEMC_H0_Model_LOOCV <- LOO(PRS_CBEMC_H0_Model)
PRS_CBEMC_H1_Model_LOOCV <- LOO(PRS_CBEMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(PRS_CBEMC_H1_Model)

###Effect Sizes

bayes_R2(PRS_CBEMC_H1_Model)

###Bayes Factor (BF01)

bayes_factor(PRS_CBEMC_H0_Model, PRS_CBEMC_H1_Model)

##Storing Posteriors

PRS_CBEMC_H0_Study6p_Posteriors <- as.data.frame(posterior_samples(PRS_CBEMC_H0_Model))
PRS_CBEMC_H1_Study6p_Posteriors <- as.data.frame(posterior_samples(PRS_CBEMC_H1_Model))









# Saving Output


