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

##Subsetting Data for Analyses

WR6_CBMC <- subset(WR6, is.na(WR6$DiversityCBMC.f) == FALSE)
WR6_MCAIM <- subset(WR6, is.na(WR6$DiversityMCAIM.f) == FALSE)
WR6_MCEMC <- subset(WR6, is.na(WR6$DiversityMCEMC.f) == FALSE)
WR6_CBEMC <- subset(WR6, is.na(WR6$DiversityCBEMC.f) == FALSE)

##Creating Predictors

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

# Assessing Data Quality --------------------------------------------------

##Excluding Participants Based on Race

WR6 <- subset(WR6, WR6$Race == 8)

##Data Quality

table(WR6$T_Gender_Check)
table(WR6$T_Race_Check)
table(WR6$Att_Check_1)

##Checking Differential Attrition by Condition

chisq.test(WR6$T_Gender_Check, WR6$Diversity.f)
chisq.test(WR6$T_Race_Check, WR6$Diversity.f)
chisq.test(WR6$Att_Check_1, WR6$Diversity.f)

##Checking Whether Checks Affected Manipulations

summary(aov(GD_Valued~Master_Outlier*Diversity.f, data=WR6))
summary(aov(GD_Acknowledged~Master_Outlier*Diversity.f, data=WR6))

##Subsetting Data

WR6 <- subset(WR6, WR6$Master_Outlier == 0)

# Checking Homogeneity of Variance -------------------------------------

leveneTest(GD_Valued~Diversity.f, data=WR6)
describeBy(WR6$GD_Valued, group=WR6$Diversity.f)

leveneTest(GD_Acknowledged~Diversity.f, data=WR6)
describeBy(WR6$GD_Acknowledged, group=WR6$Diversity.f)

leveneTest(Whites_Included~Diversity.f, data=WR6)
describeBy(WR6$Whites_Included, group=WR6$Diversity.f)

leveneTest(BECUT~Diversity.f, data=WR6)
describeBy(WR6$BECUT, group=WR6$Diversity.f)

leveneTest(Belong_r~Diversity.f, data=WR6)
describeBy(WR6$Belong_r, group=WR6$Diversity.f)

leveneTest(IA~Diversity.f, data=WR6)
describeBy(WR6$IA, group=WR6$Diversity.f)

leveneTest(GPE_r~Diversity.f, data=WR6)
describeBy(WR6$GPE_r, group=WR6$Diversity.f)

leveneTest(PRS~Diversity.f, data=WR6)
describeBy(WR6$PRS, group=WR6$Diversity.f)



# Manipulation Checks -----------------------------------------------------

##Effect of Diversity Ideology on Value of Group Differences

leveneTest(GD_Valued~Diversity.f, data=WR6)
describeBy(WR6$GD_Valued, group=WR6$Diversity.f)
oneway.test(GD_Valued ~ Diversity.f, var.equal=FALSE, data=WR6)

GD_Valued_aov <- aov(GD_Valued~Diversity.f, data=WR6)
emmeans(GD_Valued_aov, pairwise ~ Diversity.f)
etaSquared(GD_Valued_aov)

##Effect of Diversity Ideology on Acknowledgment of Group Differences

leveneTest(GD_Acknowledged~Diversity.f, data=WR6)
describeBy(WR6$GD_Acknowledged, group=WR6$Diversity.f)
oneway.test(GD_Acknowledged ~ Diversity.f, var.equal=FALSE, data=WR6)

GD_Acknowledged_aov <- aov(GD_Acknowledged~Diversity.f, data=WR6)
emmeans(GD_Acknowledged_aov, pairwise ~ Diversity.f)
etaSquared(GD_Acknowledged_aov)

##Effect of Diversity Ideology on Whites Included

leveneTest(Whites_Included~Diversity.f, data=WR6)
describeBy(WR6$Whites_Included, group=WR6$Diversity.f)
oneway.test(Whites_Included ~ Diversity.f, var.equal=FALSE, data=WR6)

Whites_Included_aov <- aov(Whites_Included~Diversity.f, data=WR6)
emmeans(Whites_Included_aov, pairwise ~ Diversity.f)
etaSquared(Whites_Included_aov)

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






# Effect of Diversity Ideology (Colorblind versus Multicultural) on Perceived Inclusion (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_CBMC_H0_Model <- brm(ZWhites_Included ~ 1, data = WR6_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 340131118)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_CBMC_H1_Model <- brm(ZWhites_Included ~ Diversity.f, data = WR6_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 805671313)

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

WhitesIncluded_CBMC_H0_Study6_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_CBMC_H0_Model))
WhitesIncluded_CBMC_H1_Study6_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_CBMC_H1_Model))
# Effect of Diversity Ideology (Colorblind versus Multicultural) on Identity Threat (Multivariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMC_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR6_CBMC, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H0_Priors, seed = 50553253)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMC_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR6_CBMC, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H1_Priors, seed = 529567667)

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

# Effect of Diversity Ideology (Colorblind versus Multicultural) on Career Opportunities (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
PRS_CBMC_H0_Model <- brm(ZPRS ~ 1, data = WR6_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 85179550)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
PRS_CBMC_H1_Model <- brm(ZPRS ~ Diversity.f, data = WR6_CBMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 319516)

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







# Effect of Diversity Ideology (Multicultural versus Exclusive Multicultural) on Whites Included (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_MCEMC_H0_Model <- brm(ZWhites_Included ~ 1, data = WR6_MCEMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 293155883)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_MCEMC_H1_Model <- brm(ZWhites_Included ~ Diversity.f, data = WR6_MCEMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 233359089)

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







# Effect of Diversity Ideology (Multicultural versus Exclusive Multicultural) on Identity Threat (Multivariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_MCEMC_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR6_MCEMC, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H0_Priors, seed = 207150467)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_MCEMC_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR6_MCEMC, chains = 4, cores = 2,
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H1_Priors, seed = 362894891)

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

# Effect of Diversity Ideology (CMulticultural versus Exclusive Multicultural) on Career Opportunities (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
PRS_MCEMC_H0_Model <- brm(ZPRS ~ 1, data = WR6_MCEMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 934240616)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
PRS_MCEMC_H1_Model <- brm(ZPRS ~ Diversity.f, data = WR6_MCEMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 646592800)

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

PRS_MCEMC_H0_Study6_Posteriors <- as.data.frame(posterior_samples(PRS_MCEMC_H0_Model))
PRS_MCEMC_H1_Study6_Posteriors <- as.data.frame(posterior_samples(PRS_MCEMC_H1_Model))







# Effect of Diversity Ideology (Colorblind versus Exclusive Multicultural) on Identity Threat (Multivariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBEMC_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR6_CBEMC, chains = 4, cores = 2,
                                     save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H0_Priors, seed = 847139494)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBEMC_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR6_CBEMC, chains = 4, cores = 2,
                                     save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H1_Priors, seed = 820517486)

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

IdentityThreat_CBEMC_H0_Study6_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBEMC_H0_Model))
IdentityThreat_CBEMC_H1_Study6_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBEMC_H1_Model))

# Effect of Diversity Ideology (Colorblind versus Exclusive Multicultural) on Career Opportunities (Univariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
PRS_CBEMC_H0_Model <- brm(ZPRS ~ 1, data = WR6_CBEMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 835825287)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
PRS_CBEMC_H1_Model <- brm(ZPRS ~ Diversity.f, data = WR6_CBEMC, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 259904906)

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

PRS_CBEMC_H0_Study6_Posteriors <- as.data.frame(posterior_samples(PRS_CBEMC_H0_Model))
PRS_CBEMC_H1_Study6_Posteriors <- as.data.frame(posterior_samples(PRS_CBEMC_H1_Model))







# Zero-Order Correlations -------------------------------------------------

##Correlations Between All Measures

Correlation_Matrix <- matrix(c(WR6$ZGD_Valued,WR6$ZGD_Acknowledged,WR6$ZWhites_Included,WR6$ZBECUT,WR6$ZBelong_r,WR6$ZNegEmot,WR6$ZGPE_r,WR6$ZPRS,WR6$ZLEI,WR6$ZNTB),
                                       nrow=SCREENED_ROW_COUNT,
                                       ncol=10)

rcorr(Correlation_Matrix, type = "pearson")

##Group Differences Valued

GD_Valued_Correlation_Matrix <- matrix(c(WR6$GD_Valued,WR6$BECUT,WR6$Belong_r,WR6$NegEmot,WR6$GPE_r,WR6$PRS),
                                       nrow=SCREENED_ROW_COUNT,
                                       ncol=5)

rcorr(GD_Valued_Correlation_Matrix, type = "pearson")

##Group Differences Acknowledged

GD_Acknowledged_Correlation_Matrix <- matrix(c(WR6$GD_Acknowledged,WR6$BECUT,WR6$Belong_r,WR6$NegEmot,WR6$GPE_r,WR6$PRS),
                                       nrow=SCREENED_ROW_COUNT,
                                       ncol=5)

rcorr(GD_Acknowledged_Correlation_Matrix, type = "pearson")

##Whites Included

Whites_Included_Correlation_Matrix <- matrix(c(WR6$Whites_Included,WR6$BECUT,WR6$Belong_r,WR6$NegEmot,WR6$GPE_r,WR6$PRS),
                                             nrow=SCREENED_ROW_COUNT,
                                             ncol=5)

rcorr(Whites_Included_Correlation_Matrix, type = "pearson")


# Saving Output


