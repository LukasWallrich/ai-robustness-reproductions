#Diversity Ideologies & White Resistance
#Study 4 Analysis Script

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
library(effsize)


# Loading Relevant Data ---------------------------------------------------

##Loading Data File

WR4 <- read.csv(file="~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Study 4/WR+DE Study 4 Data (9.9.19)(JTB).csv")

# Assessing Data Quality --------------------------------------------------

##Creating Variables

WR4$Diversity.f <- NA
WR4$Diversity.f[WR4$Diversity == -0.5] <- -0.5
WR4$Diversity.f[WR4$Diversity == 0.5] <- 0.5
WR4$Diversity.f <- as.factor(WR4$Diversity.f)
table(WR4$Diversity.f)

WR4$StatusThreat.f <- NA
WR4$StatusThreat.f[WR4$StatusThreat == -0.5] <- -0.5
WR4$StatusThreat.f[WR4$StatusThreat == 0.5] <- 0.5
WR4$StatusThreat.f <- as.factor(WR4$StatusThreat.f)
table(WR4$StatusThreat.f)

##Checking Attention Checks

table(WR4$Check_STComp)
table(WR4$Check_AgeConsistency)
table(WR4$Check_Recaptcha)
table(WR4$Race)

WR4 <- subset(WR4, WR4$Race == 8)

##Checking Differential Attrition by Condition

chisq.test(WR4$Check_STComp, WR4$Diversity.f)
chisq.test(WR4$Check_Recaptcha, WR4$Diversity.f)

chisq.test(WR4$Check_STComp, WR4$StatusThreat.f)
chisq.test(WR4$Check_Recaptcha, WR4$StatusThreat.f)

##Differential Impact on Manipulation

summary(aov(GD_Valued~Diversity.f*Master_Outlier, data=WR4))
summary(aov(GD_Acknowledged~Diversity.f*Master_Outlier, data=WR4))

# Checking Homogeneity of Variance -------------------------------------

##Checking for Homogeneity of Variance Between Conditions

WR4_C <- subset(WR4, WR4$StatusThreat == -0.5)
WR4_ST <- subset(WR4, WR4$StatusThreat == 0.5)

leveneTest(BECUT~Diversity.f, data=WR4_C)
leveneTest(BECUT~Diversity.f, data=WR4_ST)
describeBy(WR4_C$BECUT, group=WR4_C$Diversity.f)
describeBy(WR4_ST$BECUT, group=WR4_ST$Diversity.f)

leveneTest(Belong_r~Diversity.f, data=WR4_C)
leveneTest(Belong_r~Diversity.f, data=WR4_ST)
describeBy(WR4_C$Belong_r, group=WR4_C$Diversity.f)
describeBy(WR4_ST$Belong_r, group=WR4_ST$Diversity.f)

leveneTest(NegEmot~Diversity.f, data=WR4_C)
leveneTest(NegEmot~Diversity.f, data=WR4_ST)
describeBy(WR4_C$NegEmot, group=WR4_C$Diversity.f)
describeBy(WR4_ST$NegEmot, group=WR4_ST$Diversity.f)

leveneTest(GPE_r~Diversity.f, data=WR4_C)
leveneTest(GPE_r~Diversity.f, data=WR4_ST)
describeBy(WR4_C$GPE_r, group=WR4_C$Diversity.f)
describeBy(WR4_ST$GPE_r, group=WR4_ST$Diversity.f)

leveneTest(PRS~Diversity.f, data=WR4_C)
leveneTest(PRS~Diversity.f, data=WR4_ST)
describeBy(WR4_C$PRS, group=WR4_C$Diversity.f)
describeBy(WR4_ST$PRS, group=WR4_ST$Diversity.f)

leveneTest(CG~Diversity.f, data=WR4_C)
leveneTest(CG~Diversity.f, data=WR4_ST)
describeBy(WR4_C$CG, group=WR4_C$Diversity.f)
describeBy(WR4_ST$CG, group=WR4_ST$Diversity.f)

leveneTest(SI~Diversity.f, data=WR4_C)
leveneTest(SI~Diversity.f, data=WR4_ST)
describeBy(WR4_C$SI, group=WR4_C$Diversity.f)
describeBy(WR4_ST$SI, group=WR4_ST$Diversity.f)

leveneTest(Whites_Valued~Diversity.f, data=WR4_C)
leveneTest(Whites_Valued~Diversity.f, data=WR4_ST)
describeBy(WR4_C$Whites_Valued, group=WR4_C$Diversity.f)
describeBy(WR4_ST$Whites_Valued, group=WR4_ST$Diversity.f)

leveneTest(Minorities_Valued~Diversity.f, data=WR4_C)
leveneTest(Minorities_Valued~Diversity.f, data=WR4_ST)
describeBy(WR4_C$Minorities_Valued, group=WR4_C$Diversity.f)
describeBy(WR4_ST$Minorities_Valued, group=WR4_ST$Diversity.f)

leveneTest(Whites_Included~Diversity.f, data=WR4_C)
leveneTest(Whites_Included~Diversity.f, data=WR4_ST)
describeBy(WR4_C$Whites_Included, group=WR4_C$Diversity.f)
describeBy(WR4_ST$Whites_Included, group=WR4_ST$Diversity.f)

# Manipulation Checks -----------------------------------------------------

##Effect of Diversity Ideology on Value of Group Differences

WR4$Diversity.f <- as.factor(WR4$Diversity.f)
leveneTest(GD_Valued~Diversity.f, data=WR4)

describeBy(WR4$GD_Valued, group=WR4$Diversity.f)
oneway.test(GD_Valued ~ Diversity.f, var.equal=FALSE, data=WR4)

GD_Valued_aov <- aov(GD_Valued~Diversity.f*StatusThreat.f, data=WR4)
summary(GD_Valued_aov)
cohen.d(WR4$GD_Valued,WR4$Diversity.f)

##Effect of Diversity Ideology on Acknowledgment of Group Differences

leveneTest(GD_Acknowledged~Diversity.f, data=WR4)
describeBy(WR4$GD_Acknowledged, group=WR4$Diversity.f)

oneway.test(GD_Acknowledged ~ Diversity.f, var.equal=FALSE, data=WR4)

GD_Acknowledged_aov <- aov(GD_Acknowledged~Diversity.f*StatusThreat.f, data=WR4)
summary(GD_Acknowledged_aov)
cohen.d(WR4$GD_Acknowledged,WR4$Diversity.f)

# Setting Priors ----------------------------------------------------------

##Creating Predictors (-0.5 = CB, 0.5 = MC; -0.5 = Control, 0.5 = Threat)

WR4$Diversity.f <- NA
WR4$Diversity.f[WR4$Diversity == -0.5] <- -0.5
WR4$Diversity.f[WR4$Diversity == 0.5] <- 0.5
table(WR4$Diversity.f)

WR4$StatusThreat.f <- NA
WR4$StatusThreat.f[WR4$StatusThreat == -0.5] <- -0.5
WR4$StatusThreat.f[WR4$StatusThreat == 0.5] <- 0.5
table(WR4$StatusThreat.f)

##Identity Threat Multivariate H0 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR4)

IdentityThreat_H0_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

##Identity Threat Multivariate H1 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR4, rescor = TRUE)

IdentityThreat_H1_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZNegEmot"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

##Identity Threat Multivariate Main Effects H2 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f + StatusThreat.f, data = WR4)

IdentityThreat_H2_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZNegEmot"),
                              set_prior("normal(0,1)", class = "b", coef = "StatusThreat.f", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "b", coef = "StatusThreat.f", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "b", coef = "StatusThreat.f", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "b", coef = "StatusThreat.f", resp = "ZNegEmot"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

##Identity Threat Multivariate H1 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f*StatusThreat.f, data = WR4)

IdentityThreat_H3_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f", resp = "ZNegEmot"),
                              set_prior("normal(0,1)", class = "b", coef = "StatusThreat.f", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "b", coef = "StatusThreat.f", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "b", coef = "StatusThreat.f", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "b", coef = "StatusThreat.f", resp = "ZNegEmot"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f:StatusThreat.f", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f:StatusThreat.f", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f:StatusThreat.f", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "b", coef = "Diversity.f:StatusThreat.f", resp = "ZNegEmot"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                              set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

##Dependent Measures Univariate H0 Model (Weakly Informative)

get_prior(ZPRS ~ 1, data = WR4)

DV_H0_Priors <- set_prior("normal(0,1)", class = "Intercept")

##Dependent Measures Univariate H1 Model (Weakly Informative)

get_prior(ZPRS ~ Diversity.f, data = WR4)

DV_H1_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "Diversity.f"),
                  set_prior("normal(0,1)", class = "Intercept"))

# Effect of Diversity Ideology on Identity Threat (Multivariate) ----------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1, data = WR4, chains = 4, cores = 2,
                               save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H0_Priors, seed = 293692337)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f, data = WR4, chains = 4, cores = 2,
                               save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H1_Priors, seed = 453865655)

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

IdentityThreat_H0_Study4_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_H0_Model))
IdentityThreat_H1_Study4_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_H1_Model))

# Effect of Diversity Ideology on Career Opportunities (Univariate) ----------

##Null Model

runif(1, min=1, max=999999999) #setting random seed
PRS_H0_Model <- brm(ZPRS ~ 1, data = WR4, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 6717545)

##Alternative Model

runif(1, min=1, max=999999999) #setting random seed
PRS_H1_Model <- brm(ZPRS ~ Diversity.f, data = WR4, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 12872111)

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

PRS_H0_Study4_Posteriors <- as.data.frame(posterior_samples(PRS_H0_Model))
PRS_H1_Study4_Posteriors <- as.data.frame(posterior_samples(PRS_H1_Model))

# Effect of Diversity Ideology on Compassionate Goals (Univariate) ----------

##Null Model

runif(1, min=1, max=999999999) #setting random seed
CG_H0_Model <- brm(ZCG ~ 1, data = WR4, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 63083404)

##Alternative Model

runif(1, min=1, max=999999999) #setting random seed
CG_H1_Model <- brm(ZCG ~ Diversity.f, data = WR4, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 27971194)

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

CG_H0_Study4_Posteriors <- as.data.frame(posterior_samples(CG_H0_Model))
CG_H1_Study4_Posteriors <- as.data.frame(posterior_samples(CG_H1_Model))

# Effect of Diversity Ideology on Self-Image Goals (Univariate) ----------

##Null Model

runif(1, min=1, max=999999999) #setting random seed
SI_H0_Model <- brm(ZSI ~ 1, data = WR4, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 821729953)

##Alternative Model

runif(1, min=1, max=999999999) #setting random seed
SI_H1_Model <- brm(ZSI ~ Diversity.f, data = WR4, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 11073844)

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

SI_H0_Study4_Posteriors <- as.data.frame(posterior_samples(SI_H0_Model))
SI_H1_Study4_Posteriors <- as.data.frame(posterior_samples(SI_H1_Model))






# Interaction Between Diversity Ideology and Status Threat on Identity Threat (Multivariate) ----------

##Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_H2_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f+StatusThreat.f, data = WR4, chains = 4, cores = 2,
                               save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H2_Priors, seed = 457300403)

##Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_H3_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ Diversity.f*StatusThreat.f, data = WR4, chains = 4, cores = 2,
                               save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_H3_Priors, seed = 453246689)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(IdentityThreat_H2_Model)
summary(IdentityThreat_H3_Model)

##Model Fit via LOO Cross-Validation

IdentityThreat_H2_Model_LOOCV <- LOO(IdentityThreat_H2_Model)
IdentityThreat_H3_Model_LOOCV <- LOO(IdentityThreat_H3_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IdentityThreat_H3_Model)

###Effect Sizes

bayes_R2(IdentityThreat_H3_Model) - bayes_R2(IdentityThreat_H2_Model)

###Bayes Factor (BF01)

bayes_factor(IdentityThreat_H2_Model, IdentityThreat_H3_Model)

##Storing Posteriors

IdentityThreat_H2_Model_Study4_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_H2_Model))
IdentityThreat_H3_Model_Study4_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_H3_Model))

# Effect of Diversity Ideology on Whites Included (Univariate) ----------

##Null Model

runif(1, min=1, max=999999999) #setting random seed
WI_H0_Model <- brm(ZWhites_Included ~ 1, data = WR4, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 304674644)

##Alternative Model

runif(1, min=1, max=999999999) #setting random seed
WI_H1_Model <- brm(ZWhites_Included ~ Diversity.f, data = WR4, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 7897389996)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(WI_H0_Model)
summary(WI_H1_Model)

##Model Fit via LOO Cross-Validation

WI_H0_Model_LOOCV <- LOO(WI_H0_Model)
WI_H1_Model_LOOCV <- LOO(WI_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(WI_H1_Model)

###Effect Sizes

bayes_R2(WI_H1_Model)

###Bayes Factor (BF01)

bayes_factor(WI_H0_Model, WI_H1_Model)

##Storing Posteriors

WI_H0_Study4_Posteriors <- as.data.frame(posterior_samples(WI_H0_Model))
WI_H1_Study4_Posteriors <- as.data.frame(posterior_samples(WI_H1_Model))
# Effect of Diversity Ideology on Whites Differences Valued (Univariate) ----------

##Null Model

runif(1, min=1, max=999999999) #setting random seed
WDV_H0_Model <- brm(ZWhites_Valued ~ 1, data = WR4, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 314394592)

##Alternative Model

runif(1, min=1, max=999999999) #setting random seed
WDV_H1_Model <- brm(ZWhites_Valued ~ Diversity.f, data = WR4, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 381635984)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(WDV_H0_Model)
summary(WDV_H1_Model)

##Model Fit via LOO Cross-Validation

WDV_H0_Model_LOOCV <- LOO(WDV_H0_Model)
WDV_H1_Model_LOOCV <- LOO(WDV_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(WDV_H1_Model)

###Effect Sizes

bayes_R2(WDV_H1_Model)

###Bayes Factor (BF01)

bayes_factor(WDV_H0_Model, WDV_H1_Model)

##Storing Posteriors

WDV_H0_Study4_Posteriors <- as.data.frame(posterior_samples(WDV_H0_Model))
WDV_H1_Study4_Posteriors <- as.data.frame(posterior_samples(WDV_H1_Model))






# Effect of Diversity Ideology on Minorities Differences Valued (Univariate) ----------

##Null Model

runif(1, min=1, max=999999999) #setting random seed
MDV_H0_Model <- brm(ZMinorities_Valued ~ 1, data = WR4, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 996620387)

##Alternative Model

runif(1, min=1, max=999999999) #setting random seed
MDV_H1_Model <- brm(ZMinorities_Valued ~ Diversity.f, data = WR4, chains = 4, cores = 2, save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 501608185)

##Model Convergence

###Traceplots




###Sampling Efficiency Rhat

summary(MDV_H0_Model)
summary(MDV_H1_Model)

##Model Fit via LOO Cross-Validation

MDV_H0_Model_LOOCV <- LOO(MDV_H0_Model)
MDV_H1_Model_LOOCV <- LOO(MDV_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(MDV_H1_Model)

###Effect Sizes

bayes_R2(MDV_H1_Model)

###Bayes Factor (BF01)

bayes_factor(MDV_H0_Model, MDV_H1_Model)

##Storing Posteriors

MDV_H0_Study4_Posteriors <- as.data.frame(posterior_samples(MDV_H0_Model))
MDV_H1_Study4_Posteriors <- as.data.frame(posterior_samples(MDV_H1_Model))

# Zero-Order Correlations -------------------------------------------------

##Overall

Correlation_Matrix <- matrix(c(WR4$ZGD_Valued,WR4$ZGD_Acknowledged,WR4$ZWhites_Included,WR4$ZWhites_Valued,WR4$ZMinorities_Valued,WR4$ZBECUT,WR4$ZBelong_r,WR4$ZNegEmot,
                               WR4$ZGPE_r,WR4$ZPRS,WR4$ZCG,WR4$ZSI,WR4$ZLEI,WR4$ZNTB),
                                       nrow=SCREENED_ROW_COUNT,
                                       ncol=14)

rcorr(Correlation_Matrix, type = "pearson")

##Identity Concerns

Concerns_Correlation_Matrix <- matrix(c(WR4$Concerns,WR4$BECUT,WR4$Belong_r,WR4$NegEmot,WR4$GPE_r),
                             nrow=SCREENED_ROW_COUNT,
                             ncol=5)

rcorr(Concerns_Correlation_Matrix, type = "pearson")

##Identity Threat with Group-Based Exclusion and Devaluation

Inclusion_Correlation_Matrix <- matrix(c(WR4$GD_Valued,WR4$Whites_Included,WR4$Whites_Valued,WR4$Minorities_Valued,WR4$BECUT,WR4$Belong_r,WR4$NegEmot,WR4$GPE_r),
                                             nrow=SCREENED_ROW_COUNT,
                                             ncol=8)

rcorr(Inclusion_Correlation_Matrix, type = "pearson")

##Correlation Between Group Differences Valued and Whites Included

cor.test(WR4$GD_Valued,WR4$Whites_Included)
cor.test(WR4$GD_Valued,WR4$Whites_Valued)
cor.test(WR4$Minorities_Valued,WR4$Whites_Valued)


#Saving Data


