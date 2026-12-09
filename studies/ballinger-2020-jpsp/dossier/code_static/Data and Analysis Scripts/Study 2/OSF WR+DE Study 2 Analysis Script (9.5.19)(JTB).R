#Diversity Ideologies & White Resistance
#Study 2 Analysis Script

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

WR2 <- read_spss(file="~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Study 2/WR+DE Study 2 Data File.sav")

# Data Quality ------------------------------------------------------------

##Checking Differential Attrition by Condition

chisq.test(WR2$Master_Outlier, WR2$Diversity)
chisq.test(WR2$Master_Outlier, WR2$CoworkerRace)

##Checking Whether Data Quality Impacted Strength of Manipulation

summary(aov(WR2$GD_Valued~WR2$Master_Outlier*WR2$Diversity, data=WR2))

##Calculating Attention Checks

table(WR2$MC2_Check)
table(WR2$MC3_Check)
table(WR2$MC_4)
table(WR2$ATT_1)
table(WR2$ATT_2)

chisq.test(WR2$MC2_Check, WR2$Diversity)
chisq.test(WR2$MC3_Check, WR2$Diversity)
chisq.test(WR2$MC_4, WR2$Diversity)
chisq.test(WR2$ATT_1, WR2$Diversity)
chisq.test(WR2$ATT_2, WR2$Diversity)

chisq.test(WR2$MC2_Check, WR2$CoworkerRace)
chisq.test(WR2$MC3_Check, WR2$CoworkerRace)
chisq.test(WR2$MC_4, WR2$CoworkerRace)
chisq.test(WR2$ATT_1, WR2$CoworkerRace)
chisq.test(WR2$ATT_2, WR2$CoworkerRace)

##Participant Race

table(WR2$Race)

# Checking Homogeneity of Variance -------------------------------------

##Checking for Homogeneity of Variance Between Conditions

leveneTest(BECUT~as.factor(Diversity.f), data=WR2)
describeBy(WR2$BECUT, group=WR2$Diversity.f)

leveneTest(Belong_r~as.factor(Diversity.f), data=WR2)
describeBy(WR2$Belong_r, group=WR2$Diversity.f)

leveneTest(NegEmot~as.factor(Diversity.f), data=WR2)
describeBy(WR2$NegEmot, group=WR2$Diversity.f)

leveneTest(GPE_r~as.factor(Diversity.f), data=WR2)
describeBy(WR2$GPE_r, group=WR2$Diversity.f)

leveneTest(PRS~as.factor(Diversity.f), data=WR2)
describeBy(WR2$PRS, group=WR2$Diversity.f)

leveneTest(ZSB~as.factor(Diversity.f), data=WR2)
describeBy(WR2$ZSB, group=WR2$Diversity.f)

leveneTest(IT~as.factor(Diversity.f), data=WR2)
describeBy(WR2$IT, group=WR2$Diversity.f)

leveneTest(CG~as.factor(Diversity.f), data=WR2)
describeBy(WR2$CG, group=WR2$Diversity.f)

leveneTest(SI~as.factor(Diversity.f), data=WR2)
describeBy(WR2$SI, group=WR2$Diversity.f)

leveneTest(COR_V~as.factor(Diversity.f), data=WR2)
describeBy(WR2$COR_V, group=WR2$Diversity.f)

leveneTest(COR_F~as.factor(Diversity.f), data=WR2)
describeBy(WR2$COR_F, group=WR2$Diversity.f)

leveneTest(TCTS~as.factor(Diversity.f), data=WR2)
describeBy(WR2$TCTS, group=WR2$Diversity.f)

# Manipulation Check -----------------------------------------------------

##Effect of Diversity Ideology on Value of Group Differences

WR2$Diversity.f <- factor(WR2$Diversity,
                          levels = c(-0.5, 0.5),
                          labels = c("Colorblind","Multicultural"))

WR2$CoworkerRace.f <- factor(WR2$CoworkerRace,
                          levels = c(-0.5, 0.5),
                          labels = c("White","Black"))

leveneTest(GD_Valued~as.factor(Diversity.f), data=WR2)

oneway.test(GD_Valued ~ Diversity.f, var.equal=FALSE, data=WR2)
describeBy(WR2$GD_Valued, group=WR2$Diversity.f)

GD_Valued_aov <- aov(GD_Valued~Diversity.f*CoworkerRace.f,data=WR2)
summary(GD_Valued_aov)

# Setting Priors ----------------------------------------------------------

##Creating Predictor (-0.5 = CB, 0.5 = MC)

WR2$Diversity.f <- NA
WR2$Diversity.f[WR2$Diversity == -0.5] <- -0.5
WR2$Diversity.f[WR2$Diversity == 0.5] <- 0.5
table(WR2$Diversity.f)

##Identity Threat Multivariate H0 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR2)

IdentityThreat_H0_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

##Identity Threat Multivariate H1 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR2, rescor = TRUE)

IdentityThreat_H1_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZNegEmot"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

##Dependent Measures Univariate H0 Model (Weakly Informative)

get_prior(ZPRS ~ 1, data = WR2)

DV_H0_Priors <- set_prior("normal(0,1)", class = "Intercept")

##Dependent Measures Univariate H1 Model (Weakly Informative)

get_prior(ZPRS ~ Diversity.f, data = WR2)

DV_H1_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "Diversity.f"),
                   set_prior("normal(0,1)", class = "Intercept"))

# Effect of Diversity Ideology on Identity Threat (MANOVA) ---------------------------------------------------------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR2, chains = 4, cores = 2, 
                               save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H0_Priors, seed = 342710059)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR2, chains = 4, cores = 2, 
                               save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H1_Priors, seed = 304803288)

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

IdentityThreat_H0_Study2_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_H0_Model))
IdentityThreat_H1_Study2_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_H1_Model))

# Effect of Diversity Ideology on Career Opportunities ---------------------------------------------------------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
PRS_H0_Model <- brm(ZPRS ~ 1, data = WR2, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 237817655)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
PRS_H1_Model <- brm(ZPRS ~ Diversity.f, data = WR2, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 892483271)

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

PRS_H0_Study2_Posteriors <- as.data.frame(posterior_samples(PRS_H0_Model))
PRS_H1_Study2_Posteriors <- as.data.frame(posterior_samples(PRS_H1_Model))





# Effect of Diversity Ideology on Zero-Sum Beliefs ---------------------------------------------------------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
ZSB_H0_Model <- brm(ZZSB ~ 1, data = WR2, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 295183357)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
ZSB_H1_Model <- brm(ZZSB ~ Diversity.f, data = WR2, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 636828180)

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

ZSB_H0_Study2_Posteriors <- as.data.frame(posterior_samples(ZSB_H0_Model))
ZSB_H1_Study2_Posteriors <- as.data.frame(posterior_samples(ZSB_H1_Model))

# Effect of Diversity Ideology on Comfort Toward Setting ---------------------------------------------------------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
TCTS_H0_Model <- brm(ZTCTS ~ 1, data = WR2, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 384360492)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
TCTS_H1_Model <- brm(ZTCTS ~ Diversity.f, data = WR2, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 97581696)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(TCTS_H0_Model)
summary(TCTS_H1_Model)

##Model Fit via LOO Cross-Validation

TCTS_H0_Model_LOOCV <- LOO(TCTS_H0_Model)
TCTS_H1_Model_LOOCV <- LOO(TCTS_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(TCTS_H1_Model)

###Effect Sizes

bayes_R2(TCTS_H1_Model)

###Bayes Factor (BF01)

bayes_factor(TCTS_H0_Model, TCTS_H1_Model)

##Storing Posteriors

TCTS_H0_Study2_Posteriors <- as.data.frame(posterior_samples(TCTS_H0_Model))
TCTS_H1_Study2_Posteriors <- as.data.frame(posterior_samples(TCTS_H1_Model))

# Effect of Diversity Ideology on Compassionate Goals ---------------------------------------------------------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
CG_H0_Model <- brm(ZCG ~ 1, data = WR2, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 413989294)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
CG_H1_Model <- brm(ZCG ~ Diversity.f, data = WR2, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 469263801)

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

CG_H0_Study2_Posteriors <- as.data.frame(posterior_samples(CG_H0_Model))
CG_H1_Study2_Posteriors <- as.data.frame(posterior_samples(CG_H1_Model))

# Effect of Diversity Ideology on Self-Image Goals ---------------------------------------------------------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
SI_H0_Model <- brm(ZSI ~ 1, data = WR2, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 585582653)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
SI_H1_Model <- brm(ZSI ~ Diversity.f, data = WR2, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 569101591)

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

SI_H0_Study2_Posteriors <- as.data.frame(posterior_samples(SI_H0_Model))
SI_H1_Study2_Posteriors <- as.data.frame(posterior_samples(SI_H1_Model))

# Effect of Diversity Ideology on Interpersonal Trust ---------------------------------------------------------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IT_H0_Model <- brm(ZIT ~ 1, data = WR2, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 563004114)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IT_H1_Model <- brm(ZIT ~ Diversity.f, data = WR2, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 512468037)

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

IT_H0_Study2_Posteriors <- as.data.frame(posterior_samples(IT_H0_Model))
IT_H1_Study2_Posteriors <- as.data.frame(posterior_samples(IT_H1_Model))

# Effect of Diversity Ideology on Self-Image Concerns (Virtues) ---------------------------------------------------------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
CORV_H0_Model <- brm(ZCOR_V ~ 1, data = WR2, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 937136987)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
CORV_H1_Model <- brm(ZCOR_V ~ Diversity.f, data = WR2, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 821946743)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(CORV_H0_Model)
summary(CORV_H1_Model)

##Model Fit via LOO Cross-Validation

CORV_H0_Model_LOOCV <- LOO(CORV_H0_Model)
CORV_H1_Model_LOOCV <- LOO(CORV_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(CORV_H1_Model)

###Effect Sizes

bayes_R2(CORV_H1_Model)

###Bayes Factor (BF01)

bayes_factor(CORV_H0_Model, CORV_H1_Model)

##Storing Posteriors

CORV_H0_Study2_Posteriors <- as.data.frame(posterior_samples(CORV_H0_Model))
CORV_H1_Study2_Posteriors <- as.data.frame(posterior_samples(CORV_H1_Model))

# Effect of Diversity Ideology on Self-Image Concerns (Faults) ---------------------------------------------------------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
CORF_H0_Model <- brm(ZCOR_F ~ 1, data = WR2, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 965511932)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
CORF_H1_Model <- brm(ZCOR_F ~ Diversity.f, data = WR2, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 196712492)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(CORF_H0_Model)
summary(CORF_H1_Model)

##Model Fit via LOO Cross-Validation

CORF_H0_Model_LOOCV <- LOO(CORF_H0_Model)
CORF_H1_Model_LOOCV <- LOO(CORF_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(CORF_H1_Model)

###Effect Sizes

bayes_R2(CORF_H1_Model)

###Bayes Factor (BF01)

bayes_factor(CORF_H0_Model, CORF_H1_Model)

##Storing Posteriors

CORF_H0_Study2_Posteriors <- as.data.frame(posterior_samples(CORF_H0_Model))
CORF_H1_Study2_Posteriors <- as.data.frame(posterior_samples(CORF_H1_Model))

# Zero-Order Correlations -------------------------------------------------

Correlation_Matrix <- matrix(c(WR2$ZGD_Valued,WR2$ZBECUT,WR2$ZBelong_r,WR2$ZNegEmot,WR2$ZGPE_r,WR2$ZPRS,WR2$ZTCTS,WR2$ZCG,WR2$ZSI,WR2$ZZSB,WR2$ZIT,WR2$ZCOR_V,
                               WR2$ZCOR_F,WR2$ZLEI,WR2$ZNTB),
                             nrow=SCREENED_ROW_COUNT,
                             ncol=15)

rcorr(Correlation_Matrix, type = "pearson")

cor.test(WR2$ZGD_Valued, WR2$BECUT)
cor.test(WR2$ZGD_Valued, WR2$Belong_r)
cor.test(WR2$ZGD_Valued, WR2$NegEmot)
cor.test(WR2$ZGD_Valued, WR2$GPE_r)


# Saving Data and Posterior Distributions --------------------------------------------------

##Saving Results


