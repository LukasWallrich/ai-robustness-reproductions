#Diversity Ideologies & White Resistance
#Meta-Analysis Script to Calculate ICC's

#Loading Relevant Packages

library(readxl)
library(tidyverse)

#Loading Data Files

WR2 <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data Unstandardized.xlsx", sheet = 1)
WR3 <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data Unstandardized.xlsx", sheet = 2)
WR4 <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data Unstandardized.xlsx", sheet = 3)
WR5 <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data Unstandardized.xlsx", sheet = 4)
WR6 <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data Unstandardized.xlsx", sheet = 5)
WR6p <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data Unstandardized.xlsx", sheet = 6)
WR7 <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data Unstandardized.xlsx", sheet = 7)

WR <- rbind(WR2,WR3,WR4,WR5,WR6,WR6p,WR7)

#Subsetting Datasets
WR_CBMC <- WR
WR_CBMC <- subset(WR, WR$Diversity == "CB" | WR$Diversity == "MC" | WR$Diversity == "AIM")

#Calculating ICCs

WR_CBMC$GD_Valued <- as.numeric(WR_CBMC$GD_Valued)
nullModel = lmer(GD_Valued ~ (1|Study), data=WR_CBMC)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

WR_CBMC$GD_Acknowledged <- as.numeric(WR_CBMC$GD_Acknowledged)
nullModel = lmer(GD_Acknowledged ~ (1|Study), data=WR_CBMC)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

WR_CBMC$Whites_Included <- as.numeric(WR_CBMC$Whites_Included)
nullModel = lmer(Whites_Included ~ (1|Study), data=WR_CBMC)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

WR_CBMC$Whites_Valued <- as.numeric(WR_CBMC$Whites_Valued)
nullModel = lmer(Whites_Valued ~ (1|Study), data=WR_CBMC)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

WR_CBMC$Minorities_Valued <- as.numeric(WR_CBMC$Minorities_Valued)
nullModel = lmer(Minorities_Valued ~ (1|Study), data=WR_CBMC)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

WR_CBMC$BECUT <- as.numeric(WR_CBMC$BECUT)
nullModel = lmer(BECUT ~ (1|Study), data=WR_CBMC)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

WR_CBMC$Belong_r <- as.numeric(WR_CBMC$Belong_r)
nullModel = lmer(Belong_r ~ (1|Study), data=WR_CBMC)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

WR_CBMC$NegEmot <- as.numeric(WR_CBMC$NegEmot)
nullModel = lmer(NegEmot ~ (1|Study), data=WR_CBMC)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

WR_CBMC$GPE_r <- as.numeric(WR_CBMC$GPE_r)
nullModel = lmer(GPE_r ~ (1|Study), data=WR_CBMC)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

WR_CBMC$PRS <- as.numeric(WR_CBMC$PRS)
nullModel = lmer(PRS ~ (1|Study), data=WR_CBMC)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

WR_CBMC$CG <- as.numeric(WR_CBMC$CG)
nullModel = lmer(CG ~ (1|Study), data=WR_CBMC)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

WR_CBMC$SI <- as.numeric(WR_CBMC$SI)
nullModel = lmer(SI ~ (1|Study), data=WR_CBMC)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

WR_CBMC$IT <- as.numeric(WR_CBMC$IT)
nullModel = lmer(IT ~ (1|Study), data=WR_CBMC)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

WR_CBMC$ZSB <- as.numeric(WR_CBMC$ZSB)
nullModel = lmer(ZSB ~ (1|Study), data=WR_CBMC)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

WR_CBMC$Aff_Prej <- as.numeric(WR_CBMC$Aff_Prej)
nullModel = lmer(Aff_Prej ~ (1|Study), data=WR_CBMC)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

WR_CBMC$Beh_Prej <- as.numeric(WR_CBMC$Beh_Prej)
nullModel = lmer(Beh_Prej ~ (1|Study), data=WR_CBMC)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

WR_CBMC$LEI <- as.numeric(WR_CBMC$LEI)
nullModel = lmer(LEI ~ (1|Study), data=WR_CBMC)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

WR_CBMC$NTB <- as.numeric(WR_CBMC$NTB)
nullModel = lmer(NTB ~ (1|Study), data=WR_CBMC)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

WR_CBMC$Conservatism <- as.numeric(WR_CBMC$Conservatism)
nullModel = lmer(Conservatism ~ (1|Study), data=WR_CBMC)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))
