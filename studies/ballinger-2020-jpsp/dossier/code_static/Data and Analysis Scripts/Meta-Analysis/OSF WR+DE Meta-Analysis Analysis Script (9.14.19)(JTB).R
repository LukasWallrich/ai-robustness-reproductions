#Diversity Ideologies & White Resistance
#Meta-Analysis Script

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
library(readxl)
library(lme4)
library(metacor)

#Loading Data Files

WR2 <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data.xlsx", sheet = 1)
WR3 <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data.xlsx", sheet = 2)
WR4 <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data.xlsx", sheet = 3)
WR5 <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data.xlsx", sheet = 4)
WR6 <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data.xlsx", sheet = 5)
WR6p <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data.xlsx", sheet = 6)
WR7 <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data.xlsx", sheet = 7)

WR <- rbind(WR2,WR3,WR4,WR5,WR6,WR6p,WR7)

# Data Cleaning -----------------------------------------------------------

##Creating Diversity Dummy Codes

WR$DiversityCBMC.f <- NA
WR$DiversityCBMC.f[WR$Diversity == "CB"] <- -0.5
WR$DiversityCBMC.f[WR$Diversity == "MC"] <- 0.5
table(WR$DiversityCBMC.f)

WR$DiversityMCAIM.f <- NA
WR$DiversityMCAIM.f[WR$Diversity == "MC"] <- -0.5
WR$DiversityMCAIM.f[WR$Diversity == "AIM"] <- 0.5
table(WR$DiversityMCAIM.f)

WR$DiversityControlMC.f <- NA
WR$DiversityControlMC.f[WR$Diversity == "Control"] <- -0.5
WR$DiversityControlMC.f[WR$Diversity == "MC"] <- 0.5
table(WR$DiversityControlMC.f)

##Creating Interaction Dummy Codes

###Participant Gender

WR$Gender.f <- NA
WR$Gender.f[WR$Gender == "Male"] <- -0.5
WR$Gender.f[WR$Gender == "Female"] <- 0.5
table(WR$Gender.f)

###Coworker Race Manipulation

WR$CoworkerRace.f <- NA
WR$CoworkerRace.f[WR$CoworkerRace == "White"] <- -0.5
WR$CoworkerRace.f[WR$CoworkerRace == "Black"] <- 0.5
table(WR$CoworkerRace.f)

##Removing Participants Based on Race

WR <- subset(WR, WR$Race == 8)

##Subsetting Datasets for Comparisons

WR_CBMC <- subset(WR, is.na(WR$DiversityCBMC.f) == FALSE)
table(WR_CBMC$DiversityCBMC.f,WR_CBMC$Study)

WR_MCAIM <- subset(WR, WR$Study == 5 | WR$Study == 6 | WR$Study == "6p")
WR_MCAIM <- subset(WR_MCAIM, is.na(WR_MCAIM$DiversityMCAIM.f) == FALSE)
table(WR_MCAIM$DiversityMCAIM.f,WR_MCAIM$Study)

WR_ControlMC <- subset(WR, WR$Study == 5 | WR$Study == 7)
WR_ControlMC <- subset(WR_ControlMC, is.na(WR_ControlMC$DiversityControlMC.f) == FALSE)
table(WR_ControlMC$DiversityControlMC.f,WR_ControlMC$Study)

# Setting Priors for Main Effect of Colorblind versus Multicultural Ideology on Identity Threat (Multivariate) -----------------------

##Identity Threat Multivariate Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1 + (1|Study), data = WR_CBMC, rescor=TRUE)

IdentityThreat_CBMC_H0_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                   set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                   set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                   set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

##Identity Threat Multivariate H1 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + (1|Study), data = WR_CBMC, rescor=TRUE)

IdentityThreat_CBMC_H1_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBECUT"),
                                   set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBelongr"),
                                   set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZGPEr"),
                                   set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZNegEmot"),
                                   set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                   set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                   set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                   set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

# Setting Priors for Main Effect of Multicultural versus AIM Ideology on Identity Threat (Multivariate) --------

##Identity Threat Multivariate Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1 + (1|Study), data = WR_MCAIM, rescor=TRUE)

IdentityThreat_MCAIM_H0_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                    set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                    set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                    set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

##Identity Threat Multivariate H1 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityMCAIM.f + (1|Study), data = WR_MCAIM, rescor=TRUE)

IdentityThreat_MCAIM_H1_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "DiversityMCAIM.f", resp = "ZBECUT"),
                                    set_prior("normal(0,1)", class = "b", coef = "DiversityMCAIM.f", resp = "ZBelongr"),
                                    set_prior("normal(0,1)", class = "b", coef = "DiversityMCAIM.f", resp = "ZGPEr"),
                                    set_prior("normal(0,1)", class = "b", coef = "DiversityMCAIM.f", resp = "ZNegEmot"),
                                    set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                    set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                    set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                    set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))


# Setting Priors for Main Effect of Control versus Multicultural Ideology on Identity Threat (Multivariate) -----------------------------------------------------------------------

##Identity Threat Multivariate Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1 + (1|Study), data = WR_ControlMC, rescor=TRUE)

IdentityThreat_ControlMC_H0_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                        set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                        set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                        set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

##Identity Threat Multivariate H1 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityControlMC.f + (1|Study), data = WR_ControlMC, rescor=TRUE)

IdentityThreat_ControlMC_H1_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "DiversityControlMC.f", resp = "ZBECUT"),
                                        set_prior("normal(0,1)", class = "b", coef = "DiversityControlMC.f", resp = "ZBelongr"),
                                        set_prior("normal(0,1)", class = "b", coef = "DiversityControlMC.f", resp = "ZGPEr"),
                                        set_prior("normal(0,1)", class = "b", coef = "DiversityControlMC.f", resp = "ZNegEmot"),
                                        set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                        set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                        set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                        set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"))

# Setting Priors for Interaction Between Coworker Race and Colorblind versus Multicultural on Identity Threat (Multivariate) -----------------------

##Main Effects Identity Threat Multivariate Model (Weakly Informative)

WR_CBMCxCoworkerRace <- subset(WR_CBMC, WR_CBMC$Study == 2 | WR_CBMC$Study == 3)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + CoworkerRace.f + (1|Study), data = WR_CBMCxCoworkerRace, rescor=TRUE)

IdentityThreat_CBMCxCoworkerRace_H0_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZNegEmot"),
                                                set_prior("normal(0,1)", class = "b", coef = "CoworkerRace.f", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "b", coef = "CoworkerRace.f", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "b", coef = "CoworkerRace.f", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "b", coef = "CoworkerRace.f", resp = "ZNegEmot"))

##Interaction Identity Threat Multivariate H1 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f*CoworkerRace.f + (1|Study), data = WR_CBMCxCoworkerRace, rescor=TRUE)

IdentityThreat_CBMCxCoworkerRace_H1_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZNegEmot"),
                                                set_prior("normal(0,1)", class = "b", coef = "CoworkerRace.f", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "b", coef = "CoworkerRace.f", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "b", coef = "CoworkerRace.f", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "b", coef = "CoworkerRace.f", resp = "ZNegEmot"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:CoworkerRace.f", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:CoworkerRace.f", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:CoworkerRace.f", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:CoworkerRace.f", resp = "ZNegEmot"))

# Setting Priors for Interaction Between Ethnic Identification and Colorblind versus Multicultural on Identity Threat (Multivariate) -----------------------

##Main Effects Identity Threat Multivariate Model (Weakly Informative)

WR_CBMCxLEI <- subset(WR_CBMC, WR_CBMC$Study == 2 | WR_CBMC$Study == 3 | WR_CBMC$Study == 4 | WR_CBMC$Study == 5 | WR_CBMC$Study == 6 | WR_CBMC$Study == 7)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + ZLEI + (1|Study), data = WR_CBMCxLEI, rescor=TRUE)

IdentityThreat_CBMCxLEI_H0_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZLEI", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZLEI", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZLEI", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZLEI", resp = "ZNegEmot"))

##Interaction Identity Threat Multivariate H1 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f*ZLEI + (1|Study), data = WR_CBMCxLEI, rescor=TRUE)

IdentityThreat_CBMCxLEI_H1_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZLEI", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZLEI", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZLEI", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZLEI", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZLEI", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZLEI", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZLEI", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZLEI", resp = "ZNegEmot"))

# Setting Priors for Interaction Between Need to Belong and Colorblind versus Multicultural on Identity Threat (Multivariate) -----------------------

##Main Effects Identity Threat Multivariate Model (Weakly Informative)

WR_CBMCxNTB <- subset(WR_CBMC, WR_CBMC$Study == 2 | WR_CBMC$Study == 4 | WR_CBMC$Study == 5 | WR_CBMC$Study == 6 | WR_CBMC$Study == 7)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + ZNTB + (1|Study), data = WR_CBMCxNTB, rescor=TRUE)

IdentityThreat_CBMCxNTB_H0_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZNTB", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZNTB", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZNTB", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZNTB", resp = "ZNegEmot"))

##Interaction Identity Threat Multivariate H1 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f*ZNTB + (1|Study), data = WR_CBMCxNTB, rescor=TRUE)

IdentityThreat_CBMCxNTB_H1_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZNTB", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZNTB", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZNTB", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZNTB", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZNTB", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZNTB", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZNTB", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZNTB", resp = "ZNegEmot"))

# Setting Priors for Interaction Between Gender and Colorblind versus Multicultural on Identity Threat (Multivariate) -----------------------

##Main Effects Identity Threat Multivariate Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + Gender.f + (1|Study), data = WR_CBMC, rescor=TRUE)

IdentityThreat_CBMCxGender_H0_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "Gender.f", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "Gender.f", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "Gender.f", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "Gender.f", resp = "ZNegEmot"))

##Interaction Identity Threat Multivariate H1 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f*Gender.f + (1|Study), data = WR_CBMC, rescor=TRUE)

IdentityThreat_CBMCxGender_H1_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "Gender.f", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "Gender.f", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "Gender.f", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "Gender.f", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:Gender.f", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:Gender.f", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:Gender.f", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:Gender.f", resp = "ZNegEmot"))

# Setting Priors for Interaction Between Conservatism and Colorblind versus Multicultural on Identity Threat (Multivariate) -----------------------

##Main Effects Identity Threat Multivariate Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + ZConservatism + (1|Study), data = WR_CBMC, rescor=TRUE)

IdentityThreat_CBMCxConservatism_H0_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZNegEmot"),
                                                set_prior("normal(0,1)", class = "b", coef = "ZConservatism", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "b", coef = "ZConservatism", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "b", coef = "ZConservatism", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "b", coef = "ZConservatism", resp = "ZNegEmot"))

##Interaction Identity Threat Multivariate H1 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f*ZConservatism + (1|Study), data = WR_CBMC, rescor=TRUE)

IdentityThreat_CBMCxConservatism_H1_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZNegEmot"),
                                                set_prior("normal(0,1)", class = "b", coef = "ZConservatism", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "b", coef = "ZConservatism", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "b", coef = "ZConservatism", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "b", coef = "ZConservatism", resp = "ZNegEmot"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZConservatism", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZConservatism", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZConservatism", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZConservatism", resp = "ZNegEmot"))

# Setting Priors for Interaction Between Age and Colorblind versus Multicultural on Identity Threat (Multivariate) -----------------------

##Main Effects Identity Threat Multivariate Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + ZAge + (1|Study), data = WR_CBMC, rescor=TRUE)

IdentityThreat_CBMCxAge_H0_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZNegEmot"),
                                                set_prior("normal(0,1)", class = "b", coef = "ZAge", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "b", coef = "ZAge", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "b", coef = "ZAge", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "b", coef = "ZAge", resp = "ZNegEmot"))

##Interaction Identity Threat Multivariate H1 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f*ZAge + (1|Study), data = WR_CBMC, rescor=TRUE)

IdentityThreat_CBMCxAge_H1_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZNegEmot"),
                                                set_prior("normal(0,1)", class = "b", coef = "ZAge", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "b", coef = "ZAge", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "b", coef = "ZAge", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "b", coef = "ZAge", resp = "ZNegEmot"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZAge", resp = "ZBECUT"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZAge", resp = "ZBelongr"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZAge", resp = "ZGPEr"),
                                                set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZAge", resp = "ZNegEmot"))

# Setting Priors for Interaction Between SES and Colorblind versus Multicultural on Identity Threat (Multivariate) -----------------------

##Main Effects Identity Threat Multivariate Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + ZSES + (1|Study), data = WR_CBMC, rescor=TRUE)

IdentityThreat_CBMCxSES_H0_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZSES", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZSES", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZSES", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZSES", resp = "ZNegEmot"))

##Interaction Identity Threat Multivariate H1 Model (Weakly Informative)

get_prior(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f*ZSES + (1|Study), data = WR_CBMC, rescor=TRUE)

IdentityThreat_CBMCxSES_H1_Priors <- c(set_prior("normal(0,1)", class = "Intercept", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "Intercept", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZSES", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZSES", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZSES", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "ZSES", resp = "ZNegEmot"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZSES", resp = "ZBECUT"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZSES", resp = "ZBelongr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZSES", resp = "ZGPEr"),
                                       set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f:ZSES", resp = "ZNegEmot"))

# Setting Priors for Manipulation Checks (CB vs MC) and Exploratory Measures (Univariate) --------------------

##Dependent Measures Univariate H0 Model (Weakly Informative)

get_prior(ZPRS ~ 1 + (1|Study), data = WR_CBMC)

DV_H0_Priors <- set_prior("normal(0,1)", class = "Intercept")

##Dependent Measures Univariate H1 Model (Weakly Informative)

get_prior(ZPRS ~ DiversityCBMC.f + (1|Study), data = WR_CBMC)

DV_H1_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "DiversityCBMC.f"),
                  set_prior("normal(0,1)", class = "Intercept"))


# Setting Priors for Manipulation Checks (MC vs AIM) (Univariate) --------------------

##Dependent Measures Univariate H0 Model (Weakly Informative)

get_prior(ZWhites_Included ~ 1 + (1|Study), data = WR_MCAIM)

DV_H0_MCAIM_Priors <- set_prior("normal(0,1)", class = "Intercept")

##Dependent Measures Univariate H1 Model (Weakly Informative)

get_prior(ZWhites_Included ~ DiversityMCAIM.f + (1|Study), data = WR_MCAIM)

DV_H1_MCAIM_Priors <- c(set_prior("normal(0,1)", class = "b", coef = "DiversityMCAIM.f"),
                  set_prior("normal(0,1)", class = "Intercept"))


# Effect of Colorblind versus Multicultural Ideology on Group Differences Valued (Univariate) --------

##Checking Data

table(is.na(WR_CBMC$ZGD_Valued),WR_CBMC$Study)

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
GDValued_CBMC_H0_Model <- brm(ZGD_Valued ~ 1 + (1|Study), data = WR_CBMC, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                    save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 923876086)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
GDValued_CBMC_H1_Model <- brm(ZGD_Valued ~ DiversityCBMC.f + (1|Study), data = WR_CBMC, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                    save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 7225667447)

###Traceplots




###Sampling Efficiency Rhat

summary(GDValued_CBMC_H0_Model)
summary(GDValued_CBMC_H1_Model)

##Model Fit via LOO Cross-Validation

GDValued_CBMC_H0_Model_LOOCV <- LOO(GDValued_CBMC_H0_Model)
GDValued_CBMC_H1_Model_LOOCV <- LOO(GDValued_CBMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(GDValued_CBMC_H1_Model)

###Effect Sizes

bayes_R2(GDValued_CBMC_H1_Model)[1] - bayes_R2(GDValued_CBMC_H0_Model)[1]

###Hypothesis Test

bayes_factor(GDValued_CBMC_H0_Model, GDValued_CBMC_H1_Model)

###Storing Posterior

GD_Valued_CBMC_H0_Meta_Posteriors <- as.data.frame(posterior_samples(GDValued_CBMC_H0_Model))
GD_Valued_CBMC_H1_Meta_Posteriors <- as.data.frame(posterior_samples(GDValued_CBMC_H1_Model))

# Effect of Colorblind versus Multicultural Ideology on Group Differences Acknowledged (Univariate) --------

##Subsetting Data

WR_CBMC_GDAcknowledged <- subset(WR_CBMC, WR_CBMC$Study != 2)

table(is.na(WR_CBMC_GDAcknowledged$ZGD_Acknowledged),WR_CBMC_GDAcknowledged$Study)

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
GDAcknowledged_CBMC_H0_Model <- brm(ZGD_Acknowledged ~ 1 + (1|Study), data = WR_CBMC_GDAcknowledged, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                              save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 928140834)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
GDAcknowledged_CBMC_H1_Model <- brm(ZGD_Acknowledged ~ DiversityCBMC.f + (1|Study), data = WR_CBMC_GDAcknowledged, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                              save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 242635730)

###Traceplots




###Sampling Efficiency Rhat

summary(GDAcknowledged_CBMC_H0_Model)
summary(GDAcknowledged_CBMC_H1_Model)

##Model Fit via LOO Cross-Validation

GDAcknowledged_CBMC_H0_Model_LOOCV <- LOO(GDAcknowledged_CBMC_H0_Model)
GDAcknowledged_CBMC_H1_Model_LOOCV <- LOO(GDAcknowledged_CBMC_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(GDAcknowledged_CBMC_H1_Model)

###Effect Sizes

bayes_R2(GDAcknowledged_CBMC_H1_Model)[1] - bayes_R2(GDAcknowledged_CBMC_H0_Model)[1]

###Hypothesis Test

bayes_factor(GDAcknowledged_CBMC_H0_Model, GDAcknowledged_CBMC_H1_Model)

###Storing Posterior

GD_Acknowledged_CBMC_H0_Meta_Posteriors <- as.data.frame(posterior_samples(GDAcknowledged_CBMC_H0_Model))
GD_Acknowledged_CBMC_H1_Meta_Posteriors <- as.data.frame(posterior_samples(GDAcknowledged_CBMC_H1_Model))

# Effect of Colorblind versus Multicultural Ideology on Whites Included (Univariate) --------

##Subsetting Data

WR_CBMC_WhitesIncluded <- subset(WR_CBMC, WR_CBMC$Study == 4 | WR_CBMC$Study == 5 | WR_CBMC$Study == 6 | WR_CBMC$Study == "6p" | WR_CBMC$Study == 7)

table(is.na(WR_CBMC_WhitesIncluded$ZWhites_Included),WR_CBMC_WhitesIncluded$Study)

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_CBMC_H0_Model <- brm(ZWhites_Included ~ 1 + (1|Study), data = WR_CBMC_WhitesIncluded, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                    save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 267742018)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_CBMC_H1_Model <- brm(ZWhites_Included ~ DiversityCBMC.f + (1|Study), data = WR_CBMC_WhitesIncluded, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                    save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 888893722)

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

bayes_R2(WhitesIncluded_CBMC_H1_Model)[1] - bayes_R2(WhitesIncluded_CBMC_H0_Model)[1]

###Hypothesis Test

bayes_factor(WhitesIncluded_CBMC_H0_Model, WhitesIncluded_CBMC_H1_Model)

###Storing Posterior

WhitesIncluded_CBMC_H0_Meta_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_CBMC_H0_Model))
WhitesIncluded_CBMC_H1_Meta_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_CBMC_H1_Model))

# Effect of Colorblind versus Multicultural Ideology on Whites Valued (Univariate) --------

##Subsetting Data

WR_CBMC_WhitesValued <- subset(WR_CBMC, WR_CBMC$Study == 4 | WR_CBMC$Study == 5 | WR_CBMC$Study == "6p" | WR_CBMC$Study == 7)

table(is.na(WR_CBMC_WhitesValued$ZWhites_Valued),WR_CBMC_WhitesValued$Study)

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
WhitesValued_CBMC_H0_Model <- brm(ZWhites_Valued ~ 1 + (1|Study), data = WR_CBMC_WhitesValued, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                    save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 766587520)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
WhitesValued_CBMC_H1_Model <- brm(ZWhites_Valued ~ DiversityCBMC.f + (1|Study), data = WR_CBMC_WhitesValued, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                    save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 199480999)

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

bayes_R2(WhitesValued_CBMC_H1_Model)[1] - bayes_R2(WhitesValued_CBMC_H0_Model)[1]

###Hypothesis Test

bayes_factor(WhitesValued_CBMC_H0_Model, WhitesValued_CBMC_H1_Model)

###Storing Posterior

WhitesValued_CBMC_H0_Meta_Posteriors <- as.data.frame(posterior_samples(WhitesValued_CBMC_H0_Model))
WhitesValued_CBMC_H1_Meta_Posteriors <- as.data.frame(posterior_samples(WhitesValued_CBMC_H1_Model))

# Effect of Colorblind versus Multicultural Ideology on Minorities Valued (Univariate) --------

##Subsetting Data

WR_CBMC_MinoritiesValued <- subset(WR_CBMC, WR_CBMC$Study == 4 | WR_CBMC$Study == 5 | WR_CBMC$Study == "6p" | WR_CBMC$Study == 7)

table(is.na(WR_CBMC_MinoritiesValued$ZMinorities_Valued),WR_CBMC_MinoritiesValued$Study)

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
MinoritiesValued_CBMC_H0_Model <- brm(ZMinorities_Valued ~ 1 + (1|Study), data = WR_CBMC_MinoritiesValued, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                  save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 708142459)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
MinoritiesValued_CBMC_H1_Model <- brm(ZMinorities_Valued ~ DiversityCBMC.f + (1|Study), data = WR_CBMC_MinoritiesValued, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                  save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 358140014)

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

bayes_R2(MinoritiesValued_CBMC_H1_Model)[1] - bayes_R2(MinoritiesValued_CBMC_H0_Model)[1]

###Hypothesis Test

bayes_factor(MinoritiesValued_CBMC_H0_Model, MinoritiesValued_CBMC_H1_Model)

###Storing Posterior

MinoritiesValued_CBMC_H0_Meta_Posteriors <- as.data.frame(posterior_samples(MinoritiesValued_CBMC_H0_Model))
MinoritiesValued_CBMC_H1_Meta_Posteriors <- as.data.frame(posterior_samples(MinoritiesValued_CBMC_H1_Model))
# Effect of Colorblind versus Multicultural Ideology on Identity Threat (Multivariate) --------

##Checking Data

table(is.na(WR_CBMC$ZBECUT),WR_CBMC$Study)
table(is.na(WR_CBMC$ZBelong_r),WR_CBMC$Study)
table(is.na(WR_CBMC$ZNegEmot),WR_CBMC$Study)
table(is.na(WR_CBMC$ZGPE_r),WR_CBMC$Study)

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMC_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1 + (1|Study), data = WR_CBMC, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_CBMC_H0_Priors, seed = 989803198)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMC_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + (1|Study), data = WR_CBMC, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_CBMC_H1_Priors, seed = 864288683)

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

bayes_R2(IdentityThreat_CBMC_H1_Model) - bayes_R2(IdentityThreat_CBMC_H0_Model)

###Hypothesis Test

bayes_factor(IdentityThreat_CBMC_H0_Model, IdentityThreat_CBMC_H1_Model)

###Storing Posterior

IdentityThreat_CBMC_H0_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMC_H0_Model))
IdentityThreat_CBMC_H1_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMC_H1_Model))

# Effect of Colorblind versus Multicultural Ideology on Career Opportunities (Univariate) --------

##Checking Data

table(is.na(WR_CBMC$ZPRS),WR_CBMC$Study)

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
PRS_CBMC_H0_Model <- brm(ZPRS ~ 1 + (1|Study), data = WR_CBMC, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                         save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 860607264)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
PRS_CBMC_H1_Model <- brm(ZPRS ~ DiversityCBMC.f + (1|Study), data = WR_CBMC, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                         save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 41244111)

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

bayes_R2(PRS_CBMC_H1_Model) - bayes_R2(PRS_CBMC_H0_Model) 

###Hypothesis Test

bayes_factor(PRS_CBMC_H0_Model, PRS_CBMC_H1_Model)

###Storing Posterior

PRS_CBMC_H0_Meta_Posteriors <- as.data.frame(posterior_samples(PRS_CBMC_H0_Model))
PRS_CBMC_H1_Meta_Posteriors <- as.data.frame(posterior_samples(PRS_CBMC_H1_Model))

# Effect of Colorblind versus Multicultural Ideology on Compassionate Goals (Univariate) --------

##Subsetting Data

WR_CBMC_CG <- subset(WR_CBMC, WR_CBMC$Study != 6 & WR_CBMC$Study != "6p")

table(is.na(WR_CBMC_CG$ZCG),WR_CBMC_CG$Study)

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
CG_CBMC_H0_Model <- brm(ZCG ~ 1 + (1|Study), data = WR_CBMC_CG, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                         save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 860607264)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
CG_CBMC_H1_Model <- brm(ZCG ~ DiversityCBMC.f + (1|Study), data = WR_CBMC_CG, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                         save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 41244111)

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

bayes_R2(CG_CBMC_H1_Model) - bayes_R2(CG_CBMC_H0_Model)

###Hypothesis Test

bayes_factor(CG_CBMC_H0_Model, CG_CBMC_H1_Model)

###Storing Posterior

CG_CBMC_H0_Meta_Posteriors <- as.data.frame(posterior_samples(CG_CBMC_H0_Model))
CG_CBMC_H1_Meta_Posteriors <- as.data.frame(posterior_samples(CG_CBMC_H1_Model))

# Effect of Colorblind versus Multicultural Ideology on Self-Image Goals (Univariate) --------

##Subsetting Data

WR_CBMC_SI <- subset(WR_CBMC, WR_CBMC$Study != 6 & WR_CBMC$Study != "6p")

table(is.na(WR_CBMC_SI$ZSI),WR_CBMC_SI$Study)

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
SI_CBMC_H0_Model <- brm(ZSI ~ 1 + (1|Study), data = WR_CBMC_SI, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                        save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 8344355547)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
SI_CBMC_H1_Model <- brm(ZSI ~ DiversityCBMC.f + (1|Study), data = WR_CBMC_SI, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                        save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 694829082)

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

bayes_R2(SI_CBMC_H1_Model) - bayes_R2(SI_CBMC_H0_Model)

###Hypothesis Test

bayes_factor(SI_CBMC_H0_Model, SI_CBMC_H1_Model)

###Storing Posterior

SI_CBMC_H0_Meta_Posteriors <- as.data.frame(posterior_samples(SI_CBMC_H0_Model))
SI_CBMC_H1_Meta_Posteriors <- as.data.frame(posterior_samples(SI_CBMC_H1_Model))

# Effect of Colorblind versus Multicultural Ideology on Interpersonal Trust (Univariate) --------

##Subsetting Data

WR_CBMC_IT <- subset(WR_CBMC, WR_CBMC$Study == 2 | WR_CBMC$Study == 3 | WR_CBMC$Study == 5 | WR_CBMC$Study == 7)

table(is.na(WR_CBMC_IT$ZIT),WR_CBMC_IT$Study)

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IT_CBMC_H0_Model <- brm(ZIT ~ 1 + (1|Study), data = WR_CBMC_IT, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                        save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 1149973271)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IT_CBMC_H1_Model <- brm(ZIT ~ DiversityCBMC.f + (1|Study), data = WR_CBMC_IT, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                        save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 343186977)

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

bayes_R2(IT_CBMC_H1_Model) - bayes_R2(IT_CBMC_H0_Model)

###Hypothesis Test

bayes_factor(IT_CBMC_H0_Model, IT_CBMC_H1_Model)

###Storing Posterior

IT_CBMC_H0_Meta_Posteriors <- as.data.frame(posterior_samples(IT_CBMC_H0_Model))
IT_CBMC_H1_Meta_Posteriors <- as.data.frame(posterior_samples(IT_CBMC_H1_Model))

# Effect of Colorblind versus Multicultural Ideology on Zero-Sum Beliefs (Univariate) --------

##Subsetting Data

WR_CBMC_ZSB <- subset(WR_CBMC, WR_CBMC$Study == 2 | WR_CBMC$Study == 3 | WR_CBMC$Study == 5)

table(is.na(WR_CBMC_ZSB$ZZSB),WR_CBMC_ZSB$Study)

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
ZSB_CBMC_H0_Model <- brm(ZZSB ~ 1 + (1|Study), data = WR_CBMC_ZSB, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                        save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 851522611)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
ZSB_CBMC_H1_Model <- brm(ZZSB ~ DiversityCBMC.f + (1|Study), data = WR_CBMC_ZSB, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                        save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 330857082)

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

bayes_R2(ZSB_CBMC_H1_Model) - bayes_R2(ZSB_CBMC_H0_Model)

###Hypothesis Test

bayes_factor(ZSB_CBMC_H0_Model, ZSB_CBMC_H1_Model)

###Storing Posterior

ZSB_CBMC_H0_Meta_Posteriors <- as.data.frame(posterior_samples(ZSB_CBMC_H0_Model))
ZSB_CBMC_H1_Meta_Posteriors <- as.data.frame(posterior_samples(ZSB_CBMC_H1_Model))

# Effect of Colorblind versus Multicultural Ideology on Affective Prejudice (Univariate) --------

##Subsetting Data

WR_CBMC_AffPrej <- subset(WR_CBMC, WR_CBMC$Study == 3 | WR_CBMC$Study == 5 | WR_CBMC$Study == 7)

table(is.na(WR_CBMC_AffPrej$ZAff_Prej),WR_CBMC_AffPrej$Study)

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
AffPrej_CBMC_H0_Model <- brm(ZAff_Prej ~ 1 + (1|Study), data = WR_CBMC_AffPrej, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                         save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 448562906)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
AffPrej_CBMC_H1_Model <- brm(ZAff_Prej ~ DiversityCBMC.f + (1|Study), data = WR_CBMC_AffPrej, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                         save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 391576425)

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

bayes_R2(AffPrej_CBMC_H1_Model) - bayes_R2(AffPrej_CBMC_H0_Model)

###Hypothesis Test

bayes_factor(AffPrej_CBMC_H0_Model, AffPrej_CBMC_H1_Model)

###Storing Posterior

AffPrej_CBMC_H0_Meta_Posteriors <- as.data.frame(posterior_samples(AffPrej_CBMC_H0_Model))
AffPrej_CBMC_H1_Meta_Posteriors <- as.data.frame(posterior_samples(AffPrej_CBMC_H1_Model))

# Effect of Colorblind versus Multicultural Ideology on Behavioral Prejudice (Univariate) --------

##Subsetting Data

WR_CBMC_BehPrej <- subset(WR_CBMC, WR_CBMC$Study == 3 | WR_CBMC$Study == 5 | WR_CBMC$Study == 7)

table(is.na(WR_CBMC_BehPrej$ZBeh_Prej),WR_CBMC_BehPrej$Study)

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
BehPrej_CBMC_H0_Model <- brm(ZBeh_Prej ~ 1 + (1|Study), data = WR_CBMC_BehPrej, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                             save_all_pars = TRUE, iter = 10000, prior = DV_H0_Priors, seed = 796791485)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
BehPrej_CBMC_H1_Model <- brm(ZBeh_Prej ~ DiversityCBMC.f + (1|Study), data = WR_CBMC_BehPrej, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                             save_all_pars = TRUE, iter = 10000, prior = DV_H1_Priors, seed = 23690356)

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

bayes_R2(BehPrej_CBMC_H1_Model) - bayes_R2(BehPrej_CBMC_H0_Model)

###Hypothesis Test

bayes_factor(BehPrej_CBMC_H0_Model, BehPrej_CBMC_H1_Model)

###Storing Posterior

BehPrej_CBMC_H0_Meta_Posteriors <- as.data.frame(posterior_samples(BehPrej_CBMC_H0_Model))
BehPrej_CBMC_H1_Meta_Posteriors <- as.data.frame(posterior_samples(BehPrej_CBMC_H1_Model))

# Effect of Multicultural versus All-Inclusive Multicultural Ideology on Whites Included (Univariate) --------

##Subsetting Data

WR_MCAIM_WhitesIncluded <- subset(WR_MCAIM, WR_MCAIM$Study == 5 | WR_MCAIM$Study == 6 | WR_MCAIM$Study == "6p")

table(is.na(WR_MCAIM_WhitesIncluded$ZWhites_Included),WR_MCAIM_WhitesIncluded$Study)

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_MCAIM_H0_Model <- brm(ZWhites_Included ~ 1 + (1|Study), data = WR_MCAIM_WhitesIncluded, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                    save_all_pars = TRUE, iter = 100000, prior = DV_H0_MCAIM_Priors, seed = 447588701)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
WhitesIncluded_MCAIM_H1_Model <- brm(ZWhites_Included ~ DiversityMCAIM.f + (1|Study), data = WR_MCAIM_WhitesIncluded, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                    save_all_pars = TRUE, iter = 10000, prior = DV_H1_MCAIM_Priors, seed = 18264924)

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

bayes_R2(WhitesIncluded_MCAIM_H1_Model)[1] - bayes_R2(WhitesIncluded_MCAIM_H0_Model)[1]

###Hypothesis Test

bayes_factor(WhitesIncluded_MCAIM_H0_Model, WhitesIncluded_MCAIM_H1_Model)

###Storing Posterior

WhitesIncluded_MCAIM_H0_Meta_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_MCAIM_H0_Model))
WhitesIncluded_MCAIM_H1_Meta_Posteriors <- as.data.frame(posterior_samples(WhitesIncluded_MCAIM_H1_Model))

# Effect of Multicultural versus All-Inclusive Multicultural Ideology on Identity Threat (Multivariate) --------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_MCAIM_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1 + (1|Study), data = WR_MCAIM, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_MCAIM_H0_Priors, seed = 517173087)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_MCAIM_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityMCAIM.f + (1|Study), data = WR_MCAIM, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_MCAIM_H1_Priors, seed = 185175230)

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

bayes_R2(IdentityThreat_MCAIM_H1_Model) - bayes_R2(IdentityThreat_MCAIM_H0_Model)

###Hypothesis Test

bayes_factor(IdentityThreat_MCAIM_H0_Model, IdentityThreat_MCAIM_H1_Model)

###Storing Posterior

IdentityThreat_MCAIM_H0_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_MCAIM_H0_Model))
IdentityThreat_MCAIM_H1_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_MCAIM_H1_Model))


# Effect of Control versus Multicultural Ideology on Identity Threat (Multivariate) --------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_ControlMC_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ 1 + (1|Study), data = WR_ControlMC, chains = 4, cores = 16,
                                     save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_ControlMC_H0_Priors, seed = 436681329)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_ControlMC_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityControlMC.f + (1|Study), data = WR_ControlMC, chains = 4, cores = 16,
                                     save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_ControlMC_H1_Priors, seed = 826802594)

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

###Hypothesis Test

bayes_factor(IdentityThreat_ControlMC_H0_Model, IdentityThreat_ControlMC_H1_Model)

###Storing Posterior

IdentityThreat_ControlMC_H0_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_ControlMC_H0_Model))
IdentityThreat_ControlMC_H1_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_ControlMC_H1_Model))


# Interaction Between Ethnic Identification and Colorblind versus Multicultural Ideology on Identity Threat (Multivariate) --------

##Subsetting Data

WR_CBMCxLEI <- subset(WR_CBMC, WR_CBMC$Study != "6p")

table(is.na(WR_CBMCxLEI$ZLEI),WR_CBMCxLEI$Study)

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMCxLEI_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + ZLEI + (1|Study), data = WR_CBMCxLEI, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_CBMCxLEI_H0_Priors, seed = 778094181)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMCxLEI_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f*ZLEI + (1|Study), data = WR_CBMCxLEI, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                    save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_CBMCxLEI_H1_Priors, seed = 642479950)

###Traceplots




###Sampling Efficiency Rhat

summary(IdentityThreat_CBMCxLEI_H0_Model)
summary(IdentityThreat_CBMCxLEI_H1_Model)

##Model Fit via LOO Cross-Validation

IdentityThreat_CBMCxLEI_H0_Model_LOOCV <- LOO(IdentityThreat_CBMCxLEI_H0_Model)
IdentityThreat_CBMCxLEI_H1_Model_LOOCV <- LOO(IdentityThreat_CBMCxLEI_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IdentityThreat_CBMCxLEI_H1_Model)

###Effect Sizes

bayes_R2(IdentityThreat_CBMCxLEI_H1_Model) - bayes_R2(IdentityThreat_CBMCxLEI_H0_Model)

###Hypothesis Test

bayes_factor(IdentityThreat_CBMCxLEI_H0_Model, IdentityThreat_CBMCxLEI_H1_Model)

###Storing Posterior

IdentityThreat_CBMCxLEI_H0_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMCxLEI_H0_Model))
IdentityThreat_CBMCxLEI_H1_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMCxLEI_H1_Model))

# Interaction Between Need to Belong and Colorblind versus Multicultural Ideology on Identity Threat (Multivariate) --------

##Subsetting Data

WR_CBMCxNTB <- subset(WR_CBMC, WR_CBMC$Study != 3 & WR_CBMC$Study != "6p")

table(is.na(WR_CBMCxNTB$ZNTB),WR_CBMCxNTB$Study)

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMCxNTB_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + ZNTB + (1|Study), data = WR_CBMCxNTB, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                        save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_CBMCxNTB_H0_Priors, seed = 310845283)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMCxNTB_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f*ZNTB + (1|Study), data = WR_CBMCxNTB, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                        save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_CBMCxNTB_H1_Priors, seed = 10623586)

###Traceplots




###Sampling Efficiency Rhat

summary(IdentityThreat_CBMCxNTB_H0_Model)
summary(IdentityThreat_CBMCxNTB_H1_Model)

##Model Fit via LOO Cross-Validation

IdentityThreat_CBMCxNTB_H0_Model_LOOCV <- LOO(IdentityThreat_CBMCxNTB_H0_Model)
IdentityThreat_CBMCxNTB_H1_Model_LOOCV <- LOO(IdentityThreat_CBMCxNTB_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IdentityThreat_CBMCxNTB_H1_Model)

###Effect Sizes

bayes_R2(IdentityThreat_CBMCxNTB_H1_Model) - bayes_R2(IdentityThreat_CBMCxNTB_H0_Model)

###Hypothesis Test

bayes_factor(IdentityThreat_CBMCxNTB_H0_Model, IdentityThreat_CBMCxNTB_H1_Model)

###Storing Posterior

IdentityThreat_CBMCxNTB_H0_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMCxNTB_H0_Model))
IdentityThreat_CBMCxNTB_H1_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMCxNTB_H1_Model))

# Interaction Between Political Ideology and Colorblind versus Multicultural Ideology on Identity Threat (Multivariate) --------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMCxConservative_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + ZConservatism + (1|Study), data = WR_CBMC, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                           save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_CBMCxConservatism_H0_Priors, seed = 871451345)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMCxConservative_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f*ZConservatism + (1|Study), data = WR_CBMC, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                           save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_CBMCxConservatism_H1_Priors, seed = 1777326538)

###Traceplots




###Sampling Efficiency Rhat

summary(IdentityThreat_CBMCxConservative_H0_Model)
summary(IdentityThreat_CBMCxConservative_H1_Model)

##Model Fit via LOO Cross-Validation

IdentityThreat_CBMCxConservative_H0_Model_LOOCV <- LOO(IdentityThreat_CBMCxConservative_H0_Model)
IdentityThreat_CBMCxConservative_H1_Model_LOOCV <- LOO(IdentityThreat_CBMCxConservative_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IdentityThreat_CBMCxConservative_H1_Model)

###Effect Sizes

bayes_R2(IdentityThreat_CBMCxConservative_H1_Model) - bayes_R2(IdentityThreat_CBMCxConservative_H0_Model)

###Hypothesis Test

bayes_factor(IdentityThreat_CBMCxConservative_H0_Model, IdentityThreat_CBMCxConservative_H1_Model)

###Storing Posterior

IdentityThreat_CBMCxConservatism_H0_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMCxConservative_H0_Model))
IdentityThreat_CBMCxConservatism_H1_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMCxConservative_H1_Model))

# Interaction Between Coworker Race and Colorblind versus Multicultural Ideology on Identity Threat (Multivariate) --------

##Subsetting Data

WR_CBMCxCoworkerRace <- subset(WR_CBMC, WR_CBMC$Study == 2 | WR_CBMC$Study == 3)

table(is.na(WR_CBMCxCoworkerRace$CoworkerRace.f),WR_CBMCxCoworkerRace$Study)

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMCxCoworkerRace_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + CoworkerRace.f + (1|Study), data = WR_CBMCxCoworkerRace, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                                 save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_CBMCxCoworkerRace_H0_Priors, seed = 545986877)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMCxCoworkerRace_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f*CoworkerRace.f + (1|Study), data = WR_CBMCxCoworkerRace, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                                 save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_CBMCxCoworkerRace_H1_Priors, seed = 361297234)

###Traceplots




###Sampling Efficiency Rhat

summary(IdentityThreat_CBMCxCoworkerRace_H0_Model)
summary(IdentityThreat_CBMCxCoworkerRace_H1_Model)

##Model Fit via LOO Cross-Validation

IdentityThreat_CBMCxCoworkerRace_H0_Model_LOOCV <- LOO(IdentityThreat_CBMCxCoworkerRace_H0_Model)
IdentityThreat_CBMCxCoworkerRace_H1_Model_LOOCV <- LOO(IdentityThreat_CBMCxCoworkerRace_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IdentityThreat_CBMCxCoworkerRace_H1_Model)

###Effect Sizes

bayes_R2(IdentityThreat_CBMCxCoworkerRace_H1_Model) - bayes_R2(IdentityThreat_CBMCxCoworkerRace_H0_Model)

###Hypothesis Test

bayes_factor(IdentityThreat_CBMCxCoworkerRace_H0_Model, IdentityThreat_CBMCxCoworkerRace_H1_Model)

###Storing Posterior

IdentityThreat_CBMCxCoworkerRace_H0_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMCxCoworkerRace_H0_Model))
IdentityThreat_CBMCxCoworkerRace_H1_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMCxCoworkerRace_H1_Model))


# Interaction Between Gender and Colorblind versus Multicultural Ideology on Identity Threat (Multivariate) --------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMCxGender_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + Gender.f + (1|Study), data = WR_CBMC, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                           save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_CBMCxGender_H0_Priors, seed = 70987511)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMCxGender_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f*Gender.f + (1|Study), data = WR_CBMC, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                           save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_CBMCxGender_H1_Priors, seed = 219707104)

###Traceplots




###Sampling Efficiency Rhat

summary(IdentityThreat_CBMCxGender_H0_Model)
summary(IdentityThreat_CBMCxGender_H1_Model)

##Model Fit via LOO Cross-Validation

IdentityThreat_CBMCxGender_H0_Model_LOOCV <- LOO(IdentityThreat_CBMCxGender_H0_Model)
IdentityThreat_CBMCxGender_H1_Model_LOOCV <- LOO(IdentityThreat_CBMCxGender_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IdentityThreat_CBMCxGender_H1_Model)

###Effect Sizes

bayes_R2(IdentityThreat_CBMCxGender_H1_Model) - bayes_R2(IdentityThreat_CBMCxGender_H0_Model)

###Hypothesis Test

bayes_factor(IdentityThreat_CBMCxGender_H0_Model, IdentityThreat_CBMCxGender_H1_Model)

###Storing Posterior

IdentityThreat_CBMCxGender_H0_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMCxGender_H0_Model))
IdentityThreat_CBMCxGender_H1_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMCxGender_H1_Model))

# Interaction Between Age and Colorblind versus Multicultural Ideology on Identity Threat (Multivariate) --------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMCxAge_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + ZAge + (1|Study), data = WR_CBMC, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                           save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_CBMCxAge_H0_Priors, seed = 457579146)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMCxAge_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f*ZAge + (1|Study), data = WR_CBMC, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                           save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_CBMCxAge_H1_Priors, seed = 219707104)

###Traceplots




###Sampling Efficiency Rhat

summary(IdentityThreat_CBMCxAge_H0_Model)
summary(IdentityThreat_CBMCxAge_H1_Model)

##Model Fit via LOO Cross-Validation

IdentityThreat_CBMCxAge_H0_Model_LOOCV <- LOO(IdentityThreat_CBMCxAge_H0_Model)
IdentityThreat_CBMCxAge_H1_Model_LOOCV <- LOO(IdentityThreat_CBMCxAge_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IdentityThreat_CBMCxAge_H1_Model)

###Effect Sizes

bayes_R2(IdentityThreat_CBMCxAge_H1_Model) - bayes_R2(IdentityThreat_CBMCxAge_H0_Model)

###Hypothesis Test

bayes_factor(IdentityThreat_CBMCxAge_H0_Model, IdentityThreat_CBMCxAge_H1_Model)

###Storing Posterior

IdentityThreat_CBMCxAge_H0_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMCxAge_H0_Model))
IdentityThreat_CBMCxAge_H1_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMCxAge_H1_Model))

# Interaction Between Age and Colorblind versus Multicultural Ideology on Identity Threat (Online Samples Only) (Multivariate) --------

##Subsetting Data to Only Online Samples

WR_CBMC_Online <- subset(WR_CBMC, Study != "2" & Study != "5")

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMCxAgeOnline_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + ZAge + (1|Study), data = WR_CBMC_Online, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                        save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_CBMCxAge_H0_Priors, seed = 330732748)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMCxAgeOnline_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f*ZAge + (1|Study), data = WR_CBMC_Online, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                        save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_CBMCxAge_H1_Priors, seed = 582087336)

###Traceplots




###Sampling Efficiency Rhat

summary(IdentityThreat_CBMCxAgeOnline_H0_Model)
summary(IdentityThreat_CBMCxAgeOnline_H1_Model)

##Model Fit via LOO Cross-Validation

IdentityThreat_CBMCxAgeOnline_H0_Model_LOOCV <- LOO(IdentityThreat_CBMCxAgeOnline_H0_Model)
IdentityThreat_CBMCxAgeOnline_H1_Model_LOOCV <- LOO(IdentityThreat_CBMCxAgeOnline_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IdentityThreat_CBMCxAgeOnline_H1_Model)

###Effect Sizes

bayes_R2(IdentityThreat_CBMCxAgeOnline_H1_Model) - bayes_R2(IdentityThreat_CBMCxAgeOnline_H0_Model)

###Hypothesis Test

bayes_factor(IdentityThreat_CBMCxAgeOnline_H0_Model, IdentityThreat_CBMCxAgeOnline_H1_Model)

###Storing Posterior

IdentityThreat_CBMCxAgeOnline_H0_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMCxAgeOnline_H0_Model))
IdentityThreat_CBMCxAgeOnline_H1_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMCxAgeOnline_H1_Model))

# Interaction Between SES and Colorblind versus Multicultural Ideology on Identity Threat (Multivariate) --------

##Constructing Models

###Null Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMCxSES_H0_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f + ZSES + (1|Study), data = WR_CBMC, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                        save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_CBMCxSES_H0_Priors, seed = 100976072)

###Alternative Model

runif(1, min=1, max=999999999) #setting random seed
IdentityThreat_CBMCxSES_H1_Model <- brm(mvbind(ZBECUT, ZBelong_r, ZNegEmot, ZGPE_r) ~ DiversityCBMC.f*ZSES + (1|Study), data = WR_CBMC, chains = 4, cores = 16, control = list(adapt_delta = 0.99),
                                        save_all_pars = TRUE, iter = 10000, prior = IdentityThreat_CBMCxSES_H1_Priors, seed = 963071920)

 ###Traceplots




###Sampling Efficiency Rhat

summary(IdentityThreat_CBMCxSES_H0_Model)
summary(IdentityThreat_CBMCxSES_H1_Model)

##Model Fit via LOO Cross-Validation

IdentityThreat_CBMCxSES_H0_Model_LOOCV <- LOO(IdentityThreat_CBMCxSES_H0_Model)
IdentityThreat_CBMCxSES_H1_Model_LOOCV <- LOO(IdentityThreat_CBMCxSES_H1_Model)

##Results

###Parameter Estimates of Posterior (Mean and 95% Credibility Intervals)

summary(IdentityThreat_CBMCxSES_H1_Model)

###Effect Sizes

bayes_R2(IdentityThreat_CBMCxSES_H1_Model) - bayes_R2(IdentityThreat_CBMCxSES_H0_Model)

###Hypothesis Test

bayes_factor(IdentityThreat_CBMCxSES_H0_Model, IdentityThreat_CBMCxSES_H1_Model)

###Storing Posterior

IdentityThreat_CBMCxSES_H0_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMCxSES_H0_Model))
IdentityThreat_CBMCxSES_H1_Meta_Posteriors <- as.data.frame(posterior_samples(IdentityThreat_CBMCxSES_H1_Model))

# Zero-Order Correlations -------------------------------------------------

##Importing Meta-Analytic Correlations

MAC <- read.csv(file="~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/OSF WR+DE Meta-Analytic Correlations (4.29.20)(JTB).csv")

##Creating Study as Factor

MAC$Study <- as.factor(MAC$Study)

##Group Differences Valued ~ Identity Threat

metacor(GD_ValuedxBECUT, N, data=MAC, sm = "ZCOR")
metacor(GD_ValuedxBelong_r, N, data=MAC, sm = "ZCOR")
metacor(GD_ValuedxNegEmot, N, data=MAC, sm = "ZCOR")
metacor(GD_ValuedxGPE_r, N, data=MAC, sm = "ZCOR")

##Group Differences Valued ~ Whites Included

metacor(GD_ValuedxWhitesIncluded, N, data=MAC, sm = "ZCOR")

##Group Differences Valued ~ Whites Valued

metacor(GD_ValuedxWhitesValued, N, data=MAC, sm = "ZCOR")

##Minorities Valued ~ Whites Valued

metacor(WhitesValuedxMinoritiesValued, N, data=MAC, sm = "ZCOR")

##Distribution of Manipulation Check (Unstandardized)

WR2_Unstd <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data Unstandardized.xlsx", sheet = 1)
WR3_Unstd <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data Unstandardized.xlsx", sheet = 2)
WR4_Unstd <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data Unstandardized.xlsx", sheet = 3)
WR5_Unstd <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data Unstandardized.xlsx", sheet = 4)
WR6_Unstd <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data Unstandardized.xlsx", sheet = 5)
WR6p_Unstd <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data Unstandardized.xlsx", sheet = 6)
WR7_Unstd <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data Unstandardized.xlsx", sheet = 7)

WR_Unstd <- rbind(WR2_Unstd,WR3_Unstd,WR4_Unstd,WR5_Unstd,WR6_Unstd,WR6p_Unstd,WR7_Unstd)

WR_CBMC_Unstd <- subset(WR_Unstd, Diversity == "CB" | Diversity == "MC")
table(WR_CBMC_Unstd$Diversity,WR_CBMC_Unstd$GD_Valued)

WR_CBMC_Unstd_sub <- subset(WR_CBMC_Unstd, GD_Valued <= 4 & Diversity == "CB" | GD_Valued >= 4 & Diversity == "MC")

cor.test(as.numeric(WR_CBMC_Unstd_sub$GD_Valued),as.numeric(WR_CBMC_Unstd_sub$BECUT))
cor.test(as.numeric(WR_CBMC_Unstd_sub$GD_Valued),as.numeric(WR_CBMC_Unstd_sub$Belong_r))
cor.test(as.numeric(WR_CBMC_Unstd_sub$GD_Valued),as.numeric(WR_CBMC_Unstd_sub$NegEmot))
cor.test(as.numeric(WR_CBMC_Unstd_sub$GD_Valued),as.numeric(WR_CBMC_Unstd_sub$GPE_r))

# Saving Output -----------------------------------------------------------


