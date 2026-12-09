#Diversity Ideologies & White Resistance
#Study 6 Supplemental Analysis Script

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

# Loading Relevant Data  ---------------------------------------------------

##Loading Data File

WR6 <- read_spss(file="~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Study 6/WR+DE Study 6 Data File.sav")

##Creating Diversity Factor

WR6$Diversity.f <- as.factor(WR6$Diversity)

contrasts(WR6$Diversity.f) <- contr.treatment(4, base = 2)

##Creating Diversity Dummy Codes

WR6$DiversityCBMC.f <- NA
WR6$DiversityCBMC.f[WR6$Diversity.f == 1] <- -0.5
WR6$DiversityCBMC.f[WR6$Diversity.f == 2] <- 0.5

WR6$DiversityMCAIM.f <- NA
WR6$DiversityMCAIM.f[WR6$Diversity.f == 2] <- -0.5
WR6$DiversityMCAIM.f[WR6$Diversity.f == 3] <- 0.5

WR6$DiversityMCEMC.f <- NA
WR6$DiversityMCEMC.f[WR6$Diversity.f == 2] <- -0.5
WR6$DiversityMCEMC.f[WR6$Diversity.f == 4] <- 0.5

WR6$DiversityCBEMC.f <- NA
WR6$DiversityCBEMC.f[WR6$Diversity.f == 1] <- -0.5
WR6$DiversityCBEMC.f[WR6$Diversity.f == 4] <- 0.5

#Subsetting Data

WR6_Exclusions <- subset(WR6,WR6$Master_Outlier == 0)

##Subsetting Data for Analyses

###Exclusions

WR6_CBMC <- subset(WR6, is.na(WR6$DiversityCBMC.f) == FALSE)
WR6_MCAIM <- subset(WR6, is.na(WR6$DiversityMCAIM.f) == FALSE)
WR6_MCEMC <- subset(WR6, is.na(WR6$DiversityMCEMC.f) == FALSE)
WR6_CBEMC <- subset(WR6, is.na(WR6$DiversityCBEMC.f) == FALSE)

###All Participants

WR6_CBMC_Exclusions <- subset(WR6_Exclusions, is.na(WR6_Exclusions$DiversityCBMC.f) == FALSE)
WR6_MCAIM_Exclusions <- subset(WR6_Exclusions, is.na(WR6_Exclusions$DiversityMCAIM.f) == FALSE)
WR6_MCEMC_Exclusions <- subset(WR6_Exclusions, is.na(WR6_Exclusions$DiversityMCEMC.f) == FALSE)
WR6_CBEMC_Exclusions <- subset(WR6_Exclusions, is.na(WR6_Exclusions$DiversityCBEMC.f) == FALSE)

##Creating Predictors

###All Participants

WR6_CBMC$Diversity.f <- as.numeric(WR6_CBMC$Diversity.f)
WR6_CBMC$Diversity.f[WR6_CBMC$Diversity.f == 1] <- -0.5
WR6_CBMC$Diversity.f[WR6_CBMC$Diversity.f == 2] <- 0.5
table(WR6_CBMC$Diversity.f)

WR6_MCAIM$Diversity.f <- as.numeric(WR6_MCAIM$Diversity.f)
WR6_MCAIM$Diversity.f[WR6_MCAIM$Diversity.f == 2] <- -0.5
WR6_MCAIM$Diversity.f[WR6_MCAIM$Diversity.f == 4] <- 0.5
table(WR6_MCAIM$Diversity.f)

WR6_MCEMC$Diversity.f <- as.numeric(WR6_MCEMC$Diversity.f)
WR6_MCEMC$Diversity.f[WR6_MCEMC$Diversity.f == 2] <- -0.5
WR6_MCEMC$Diversity.f[WR6_MCEMC$Diversity.f == 4] <- 0.5
table(WR6_MCEMC$Diversity.f)

WR6_CBEMC$Diversity.f <- as.numeric(WR6_CBEMC$Diversity.f)
WR6_CBEMC$Diversity.f[WR6_CBEMC$Diversity.f == 1] <- -0.5
WR6_CBEMC$Diversity.f[WR6_CBEMC$Diversity.f == 4] <- 0.5
table(WR6_CBEMC$Diversity.f)

###Exclusions

WR6_CBMC_Exclusions$Diversity.f <- as.numeric(WR6_CBMC_Exclusions$Diversity.f)
WR6_CBMC_Exclusions$Diversity.f[WR6_CBMC_Exclusions$Diversity.f == 1] <- -0.5
WR6_CBMC_Exclusions$Diversity.f[WR6_CBMC_Exclusions$Diversity.f == 2] <- 0.5
table(WR6_CBMC_Exclusions$Diversity.f)

WR6_MCAIM_Exclusions$Diversity.f <- as.numeric(WR6_MCAIM_Exclusions$Diversity.f)
WR6_MCAIM_Exclusions$Diversity.f[WR6_MCAIM_Exclusions$Diversity.f == 2] <- -0.5
WR6_MCAIM_Exclusions$Diversity.f[WR6_MCAIM_Exclusions$Diversity.f == 4] <- 0.5
table(WR6_MCAIM_Exclusions$Diversity.f)

WR6_MCEMC_Exclusions$Diversity.f <- as.numeric(WR6_MCEMC_Exclusions$Diversity.f)
WR6_MCEMC_Exclusions$Diversity.f[WR6_MCEMC_Exclusions$Diversity.f == 2] <- -0.5
WR6_MCEMC_Exclusions$Diversity.f[WR6_MCEMC_Exclusions$Diversity.f == 4] <- 0.5
table(WR6_MCEMC_Exclusions$Diversity.f)

WR6_CBEMC_Exclusions$Diversity.f <- as.numeric(WR6_CBEMC_Exclusions$Diversity.f)
WR6_CBEMC_Exclusions$Diversity.f[WR6_CBEMC_Exclusions$Diversity.f == 1] <- -0.5
WR6_CBEMC_Exclusions$Diversity.f[WR6_CBEMC_Exclusions$Diversity.f == 4] <- 0.5
table(WR6_CBEMC_Exclusions$Diversity.f)


# Setting Priors ----------------------------------------------------------

##Identity Threat Multivariate Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR6_CBMC)

IdentityThreat_H0_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

##Identity Threat Multivariate H1 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR6_CBMC, rescor = TRUE)

IdentityThreat_H1_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZNegEmot"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

##Dependent Measures Univariate H0 Model (Weakly Informative)

get_prior(ZPRS ~ 1, data = WR6_CBMC)

DV_H0_Priors <- set_prior("normal(0,1)", class = "Intercept")

##Dependent Measures Univariate H1 Model (Weakly Informative)

get_prior(ZPRS ~ Diversity.f, data = WR6_CBMC)

DV_H1_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "Diversity.f"),
                  set_prior("normal(0,1)", class = "Intercept"))






# Effect of Diversity Ideology (Multicultural versus All-Inclusive Multicultural) on Whites Included (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_MCAIM_H0_Model_Exclusions <- brm(ZWhites_Included ~ 1, data = WR6_MCAIM_Exclusions, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 181723007)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_MCAIM_H1_Model_Exclusions <- brm(ZWhites_Included ~ Diversity.f, data = WR6_MCAIM_Exclusions, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 44273830)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(WhitesIncluded_MCAIM_H0_Model_Exclusions)
summary(WhitesIncluded_MCAIM_H1_Model_Exclusions)

##Model Fit via LOO Cross-Validation

WhitesIncluded_MCAIM_H0_Model_Exclusions_LOOCV <- LOO(WhitesIncluded_MCAIM_H0_Model_Exclusions)
WhitesIncluded_MCAIM_H1_Model_Exclusions_LOOCV <- LOO(WhitesIncluded_MCAIM_H1_Model_Exclusions)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(WhitesIncluded_MCAIM_H1_Model_Exclusions)

###Effect Sizes

bayes_R2(WhitesIncluded_MCAIM_H1_Model_Exclusions)

###Bayes Factor (BF01)

bayes_factor(WhitesIncluded_MCAIM_H0_Model_Exclusions, WhitesIncluded_MCAIM_H1_Model_Exclusions)

##Storing Posteriors

WhitesIncluded_MCAIM_H0_Study6_Exclusions_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_MCAIM_H0_Model_Exclusions))
WhitesIncluded_MCAIM_H1_Study6__Exclusions_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_MCAIM_H1_Model_Exclusions))







# Effect of Diversity Ideology (Multicultural versus All-Inclusive Multicultural) on Identity Threat (Multivariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_MCAIM_H0_Model_Exclusions <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR6_MCAIM_Exclusions, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H0_Priors, seed = 334444017)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_MCAIM_H1_Model_Exclusions <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR6_MCAIM_Exclusions, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H1_Priors, seed = 53276398)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(IdentityThreat_MCAIM_H0_Model_Exclusions)
summary(IdentityThreat_MCAIM_H1_Model_Exclusions)

##Model Fit via LOO Cross-Validation

IdentityThreat_MCAIM_H0_Model_Exclusions_LOOCV <- LOO(IdentityThreat_MCAIM_H0_Model_Exclusions, reloo = TRUE)
IdentityThreat_MCAIM_H1_Model_Exclusions_LOOCV <- LOO(IdentityThreat_MCAIM_H1_Model_Exclusions, reloo = TRUE)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IdentityThreat_MCAIM_H1_Model_Exclusions)

###Effect Sizes

bayes_R2(IdentityThreat_MCAIM_H1_Model_Exclusions)

###Bayes Factor (BF01)

bayes_factor(IdentityThreat_MCAIM_H0_Model_Exclusions, IdentityThreat_MCAIM_H1_Model_Exclusions)

##Storing Posteriors

IdentityThreat_MCAIM_H0_Study6_Posteriors_Exclusions <- as.data.frame(posterior_samples(IdentityThreat_MCAIM_H0_Model_Exclusions))
IdentityThreat_MCAIM_H1_Study6_Posteriors_Exclusions <- as.data.frame(posterior_samples(IdentityThreat_MCAIM_H1_Model_Exclusions))






# All Participants: Manipulation Checks -----------------------------------------------------

##Effect of Diversity Ideology on Value of Group Differences

leveneTest(GD_Valued~Diversity.f, data=WR6)
describeBy(WR6$GD_Valued, group=WR6$Diversity.f)

oneway.test(GD_Valued ~ Diversity.f, var.equal=FALSE, data=WR6)
GD_Valued_aov <- aov(GD_Valued~Diversity.f, data=WR6)
emmeans(GD_Valued_aov, pairwise~Diversity.f)
etaSquared(GD_Valued_aov)

##Effect of Diversity Ideology on Acknowledgment of Group Differences

leveneTest(GD_Acknowledged~Diversity.f, data=WR6)
describeBy(WR6$GD_Acknowledged, group=WR6$Diversity.f)

oneway.test(GD_Acknowledged ~ Diversity.f, var.equal=FALSE, data=WR6)
GD_Acknowledged_aov <- aov(GD_Acknowledged~Diversity.f, data=WR6)
emmeans(GD_Acknowledged_aov, pairwise~Diversity.f)
etaSquared(GD_Acknowledged_aov)

##Effect of Diversity Ideology on Whites Included

leveneTest(Whites_Included~Diversity.f, data=WR6)
describeBy(WR6$Whites_Included, group=WR6$Diversity.f)

oneway.test(Whites_Included ~ Diversity.f, var.equal=FALSE, data=WR6)
Whites_Included_aov <- aov(Whites_Included~Diversity.f, data=WR6)
emmeans(Whites_Included_aov, pairwise~Diversity.f)
etaSquared(Whites_Included_aov)

# All Participants: Effect of Diversity Ideology (Colorblind versus Multicultural) on Identity Threat (Multivariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMC_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR6_CBMC, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H0_Priors, seed = 60551828)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMC_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR6_CBMC, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H1_Priors, seed = 933971617)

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

IdentityThreat_CBMC_H0_Study6_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMC_H0_Model))
IdentityThreat_CBMC_H1_Study6_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMC_H1_Model))

# All Participants: Effect of Diversity Ideology (Colorblind versus Multicultural) on Career Opportunities (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
PRS_CBMC_H0_Model <- brm(ZPRS ~ 1, data = WR6_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 89385400)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
PRS_CBMC_H1_Model <- brm(ZPRS ~ Diversity.f, data = WR6_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 428864304)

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

PRS_CBMC_H0_Study6_Posteriors <- as.data.frame(posterior_samples(PRS_CBMC_H0_Model))
PRS_CBMC_H1_Study6_Posteriors <- as.data.frame(posterior_samples(PRS_CBMC_H1_Model))







# All Participants: Effect of Diversity Ideology (Multicultural versus AIM) on Whites Included (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_MCAIM_H0_Model <- brm(ZWhites_Included ~ 1, data = WR6_MCAIM, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 814077083)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_MCAIM_H1_Model <- brm(ZWhites_Included ~ Diversity.f, data = WR6_MCAIM, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 192196218)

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

WhitesIncluded_MCAIM_H0_Study6_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_MCAIM_H0_Model))
WhitesIncluded_MCAIM_H1_Study6_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_MCAIM_H1_Model))







# All Participants: Effect of Diversity Ideology (Multicultural versus AIM) on Identity Threat (Multivariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_MCAIM_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR6_MCAIM, chains = 4, cores = 2,
                                     save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H0_Priors, seed = 64301384)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_MCAIM_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR6_MCAIM, chains = 4, cores = 2,
                                     save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H1_Priors, seed = 550926096)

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

IdentityThreat_MCAIM_H0_Study6_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_MCAIM_H0_Model))
IdentityThreat_MCAIM_H1_Study6_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_MCAIM_H1_Model))




# All Participants: Effect of Diversity Ideology (Multicultural versus Exclusive Multicultural) on Whites Included (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_MCEMC_H0_Model <- brm(ZWhites_Included ~ 1, data = WR6_MCEMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 869871420)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_MCEMC_H1_Model <- brm(ZWhites_Included ~ Diversity.f, data = WR6_MCEMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 255202904)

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

WhitesIncluded_MCEMC_H0_Study6_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_MCEMC_H0_Model))
WhitesIncluded_MCEMC_H1_Study6_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_MCEMC_H1_Model))







# All Participants: Effect of Diversity Ideology (Multicultural versus Exclusive Multicultural) on Identity Threat (Multivariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_MCEMC_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR6_MCEMC, chains = 4, cores = 2,
                                     save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H0_Priors, seed = 285951696)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_MCEMC_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR6_MCEMC, chains = 4, cores = 2,
                                     save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H1_Priors, seed = 958629499)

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

IdentityThreat_MCEMC_H0_Study6_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_MCEMC_H0_Model))
IdentityThreat_MCEMC_H1_Study6_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_MCEMC_H1_Model))


# Savomg Data




# Saving Data Output ------------------------------------------------------


