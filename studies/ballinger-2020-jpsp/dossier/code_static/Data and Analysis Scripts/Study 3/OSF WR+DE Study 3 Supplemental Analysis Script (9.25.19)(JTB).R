#Diversity Ideologies & White Resistance
#Study 3 Supplemental Analysis Script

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

#Loading Data File

WR3 <- read_spss(file="~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Study 3/WR+DE Study 3 Data File.sav")

# Manipulation Check -----------------------------------------------------

##Effect of Diversity Ideology on Value of Group Differences

WR3$Diversity.f <- factor(WR3$Diversity,
                          levels = c(-0.5, 0.5),
                          labels = c("Colorblind","Multicultural"))

WR3$CoworkerRace.f <- factor(WR3$CoworkerRace,
                             levels = c(-0.5, 0.5),
                             labels = c("White","Black"))

leveneTest(GD_Valued~as.factor(Diversity.f), data=WR3)
describeBy(WR3$GD_Valued, group=WR3$Diversity.f)

oneway.test(GD_Valued ~ Diversity.f, var.equal=FALSE, data=WR3)

GD_Valued_aov <- aov(GD_Valued~Diversity.f*CoworkerRace.f,data=WR3)
summary(GD_Valued_aov)

##Effect of Diversity Ideology on Acknowledgment of Group Differences

leveneTest(GD_Acknowledged~as.factor(Diversity.f), data=WR3)
describeBy(WR3$GD_Acknowledged, group=WR3$Diversity.f)

oneway.test(GD_Acknowledged ~ Diversity.f, var.equal=FALSE, data=WR3)

GD_Acknowledged_aov <- aov(GD_Acknowledged~Diversity.f*CoworkerRace.f,data=WR3)
summary(GD_Acknowledged_aov)

# Setting Priors ----------------------------------------------------------

##Creating Predictor (-0.5 = CB, 0.5 = MC)

WR3$Diversity.f <- NA
WR3$Diversity.f[WR3$Diversity == -0.5] <- -0.5
WR3$Diversity.f[WR3$Diversity == 0.5] <- 0.5
table(WR3$Diversity.f)

##Identity Threat Multivariate H0 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR3)

IdentityThreat_H0_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

##Identity Threat Multivariate H1 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR3, rescor = TRUE)

IdentityThreat_H1_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZNegEmot"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

##Dependent Measures Univariate H0 Model (Weakly Informative)

get_prior(ZPRS ~ 1, data = WR3)

DV_H0_Priors <- set_prior("normal(0,1)", class = "Intercept")

##Dependent Measures Univariate H1 Model (Weakly Informative)

get_prior(ZPRS ~ Diversity.f, data = WR3)

DV_H1_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "Diversity.f"),
                  set_prior("normal(0,1)", class = "Intercept"))

# Effect of Diversity Ideology on Identity Threat (MANOVA) ---------------------------------------------------------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR3, chains = 4, cores = 2, 
                               save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H0_Priors, seed = 996620387)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR3, chains = 4, cores = 2, 
                               save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H1_Priors, seed = 501608185)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(IdentityThreat_H0_Model)
summary(IdentityThreat_H1_Model)

##Model Fit via LOO Cross-Validation

IdentityThreat_H0_Model_LOOCV <- LOO(IdentityThreat_H0_Model)
IdentityThreat_H1_Model_LOOCV <- LOO(IdentityThreat_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IdentityThreat_H1_Model)

###Effect Sizes

bayes_R2(IdentityThreat_H1_Model)

###Bayes Factor (BF01)

bayes_factor(IdentityThreat_H0_Model, IdentityThreat_H1_Model)

##Storing Posteriors

IdentityThreat_H0_Study3_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_H0_Model))
IdentityThreat_H1_Study3_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_H1_Model))

# Effect of Diversity Ideology on Career Opportunities ---------------------------------------------------------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
PRS_H0_Model <- brm(ZPRS ~ 1, data = WR3, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 707840885)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
PRS_H1_Model <- brm(ZPRS ~ Diversity.f, data = WR3, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 60486611)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(PRS_H0_Model)
summary(PRS_H1_Model)

##Model Fit via LOO Cross-Validation

PRS_H0_Model_LOOCV <- LOO(PRS_H0_Model)
PRS_H1_Model_LOOCV <- LOO(PRS_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(PRS_H1_Model)

###Effect Sizes

bayes_R2(PRS_H1_Model)

###Bayes Factor (BF01)

bayes_factor(PRS_H0_Model, PRS_H1_Model)

##Storing Posteriors

PRS_H0_Study3_Posteriors <- as.data.frame(posterior_samples(PRS_H0_Model))
PRS_H1_Study3_Posteriors <- as.data.frame(posterior_samples(PRS_H1_Model))







# Effect of Diversity Ideology on Zero-Sum Beliefs ---------------------------------------------------------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
ZSB_H0_Model <- brm(ZZSB ~ 1, data = WR3, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 849048466)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
ZSB_H1_Model <- brm(ZZSB ~ Diversity.f, data = WR3, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 240310507)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(ZSB_H0_Model)
summary(ZSB_H1_Model)

##Model Fit via LOO Cross-Validation

ZSB_H0_Model_LOOCV <- LOO(ZSB_H0_Model)
ZSB_H1_Model_LOOCV <- LOO(ZSB_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(ZSB_H1_Model)

###Effect Sizes

bayes_R2(ZSB_H1_Model)

###Bayes Factor (BF01)

bayes_factor(ZSB_H0_Model, ZSB_H1_Model)

##Storing Posteriors

ZSB_H0_Study3_Posteriors <- as.data.frame(posterior_samples(ZSB_H0_Model))
ZSB_H1_Study3_Posteriors <- as.data.frame(posterior_samples(ZSB_H1_Model))

# Effect of Diversity Ideology on Compassionate Goals ---------------------------------------------------------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
CG_H0_Model <- brm(ZCG ~ 1, data = WR3, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 339407317)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
CG_H1_Model <- brm(ZCG ~ Diversity.f, data = WR3, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 344958610)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(CG_H0_Model)
summary(CG_H1_Model)

##Model Fit via LOO Cross-Validation

CG_H0_Model_LOOCV <- LOO(CG_H0_Model)
CG_H1_Model_LOOCV <- LOO(CG_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(CG_H1_Model)

###Effect Sizes

bayes_R2(CG_H1_Model)

###Bayes Factor (BF01)

bayes_factor(CG_H0_Model, CG_H1_Model)

##Storing Posteriors

CG_H0_Study3_Posteriors <- as.data.frame(posterior_samples(CG_H0_Model))
CG_H1_Study3_Posteriors <- as.data.frame(posterior_samples(CG_H1_Model))

# Effect of Diversity Ideology on Self-Image Goals ---------------------------------------------------------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
SI_H0_Model <- brm(ZSI ~ 1, data = WR3, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 139786799)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
SI_H1_Model <- brm(ZSI ~ Diversity.f, data = WR3, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 990143432)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(SI_H0_Model)
summary(SI_H1_Model)

##Model Fit via LOO Cross-Validation

SI_H0_Model_LOOCV <- LOO(SI_H0_Model)
SI_H1_Model_LOOCV <- LOO(SI_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(SI_H1_Model)

###Effect Sizes

bayes_R2(SI_H1_Model)

###Bayes Factor (BF01)

bayes_factor(SI_H0_Model, SI_H1_Model)

##Storing Posteriors

SI_H0_Study3_Posteriors <- as.data.frame(posterior_samples(SI_H0_Model))
SI_H1_Study3_Posteriors <- as.data.frame(posterior_samples(SI_H1_Model))

# Effect of Diversity Ideology on Interpersonal Trust ---------------------------------------------------------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IT_H0_Model <- brm(ZIT ~ 1, data = WR3, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 749622371)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IT_H1_Model <- brm(ZIT ~ Diversity.f, data = WR3, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 214825315)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(IT_H0_Model)
summary(IT_H1_Model)

##Model Fit via LOO Cross-Validation

IT_H0_Model_LOOCV <- LOO(IT_H0_Model)
IT_H1_Model_LOOCV <- LOO(IT_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IT_H1_Model)

###Effect Sizes

bayes_R2(IT_H1_Model)

###Bayes Factor (BF01)

bayes_factor(IT_H0_Model, IT_H1_Model)

##Storing Posteriors

IT_H0_Study3_Posteriors <- as.data.frame(posterior_samples(IT_H0_Model))
IT_H1_Study3_Posteriors <- as.data.frame(posterior_samples(IT_H1_Model))

# Effect of Diversity Ideology on Affective Prejudice ---------------------------------------------------------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
AffPrej_H0_Model <- brm(ZB_Prej ~ 1, data = WR3, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 822148245)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
AffPrej_H1_Model <- brm(ZB_Prej ~ Diversity.f, data = WR3, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 40121814)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(AffPrej_H0_Model)
summary(AffPrej_H1_Model)

##Model Fit via LOO Cross-Validation

AffPrej_H0_Model_LOOCV <- LOO(AffPrej_H0_Model)
AffPrej_H1_Model_LOOCV <- LOO(AffPrej_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(AffPrej_H1_Model)

###Effect Sizes

bayes_R2(AffPrej_H1_Model)

###Bayes Factor (BF01)

bayes_factor(AffPrej_H0_Model, AffPrej_H1_Model)

##Storing Posteriors

AffPrej_H0_Study3_Posteriors <- as.data.frame(posterior_samples(AffPrej_H0_Model))
AffPrej_H1_Study3_Posteriors <- as.data.frame(posterior_samples(AffPrej_H1_Model))

# Effect of Diversity Ideology on Behavioral Prejudice ---------------------------------------------------------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
BehPrej_H0_Model <- brm(ZBeh_Prej ~ 1, data = WR3, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 13749091)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
BehPrej_H1_Model <- brm(ZBeh_Prej ~ Diversity.f, data = WR3, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 712955952)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(BehPrej_H0_Model)
summary(BehPrej_H1_Model)

##Model Fit via LOO Cross-Validation

BehPrej_H0_Model_LOOCV <- LOO(BehPrej_H0_Model)
BehPrej_H1_Model_LOOCV <- LOO(BehPrej_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(BehPrej_H1_Model)

###Effect Sizes

bayes_R2(BehPrej_H1_Model)

###Bayes Factor (BF01)

bayes_factor(BehPrej_H0_Model, BehPrej_H1_Model)

##Storing Posteriors

BehPrej_H0_Study3_Posteriors <- as.data.frame(posterior_samples(BehPrej_H0_Model))
BehPrej_H1_Study3_Posteriors <- as.data.frame(posterior_samples(BehPrej_H1_Model))

# Zero-Order Correlations -------------------------------------------------

GDValued_Correlation_Matrix <- matrix(c(WR3$ZGD_Valued,WR3$ZBECUT,WR3$ZBelong_r,WR3$ZNegEmot,WR3$ZGPE_r),
                             nrow=SCREENED_ROW_COUNT,
                             ncol=5)

rcorr(GDValued_Correlation_Matrix, type = "pearson")

GDAcknowledged_Correlation_Matrix <- matrix(c(WR3$ZGD_Acknowledged,WR3$ZBECUT,WR3$ZBelong_r,WR3$ZNegEmot,WR3$ZGPE_r),
                                      nrow=SCREENED_ROW_COUNT,
                                      ncol=5)

rcorr(GDAcknowledged_Correlation_Matrix, type = "pearson")

# Saving Data and Posterior Distributions --------------------------------------------------

##Saving Results



