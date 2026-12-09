#White Resistance to Diversity Ideologies
#GSS Longitudinal Data Attitude Change
#Study 1

#Loading Relevant Libraries

library(readxl)
library(psych)
library(tidyverse)
library(reghelper)
library(emmeans)
library(lme4)
options(scipen = 999)

#Importing Data

GSS <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Study 1/GSS Raw Data (8.22.19)(JTB).xls")

#Subset Data for Years 2008-Present, White Participants, and Relevant 

GSS <- subset(GSS, GSS$`Gss year for this respondent` >=2008 & GSS$`Race of respondent` == "White")

table(GSS$`Gss year for this respondent`)

# Data Cleaning: Dependendent Measures -----------------------------------------------------------

##Affirmative Action Attitudes

###Ensuring missing data did not vary by year

GSS$AA_Attitudes_md <- GSS$`Favor preference in hiring blacks`

GSS$AA_Attitudes_md[GSS$AA_Attitudes_md == "Strongly oppose pref"] <- 1
GSS$AA_Attitudes_md[GSS$AA_Attitudes_md == "Oppose pref"] <- 1
GSS$AA_Attitudes_md[GSS$AA_Attitudes_md == "Support pref"] <- 1
GSS$AA_Attitudes_md[GSS$AA_Attitudes_md == "Strongly support pref"] <- 1
GSS$AA_Attitudes_md[GSS$AA_Attitudes_md == "Don't know" | GSS$AA_Attitudes_md == "No answer"] <- 0
GSS$AA_Attitudes_md <- as.numeric(GSS$AA_Attitudes_md)
table(GSS$AA_Attitudes_md)
chisq.test(GSS$Year_c,GSS$AA_Attitudes_md)

###Recoding dependent measure

GSS$AA_Attitudes <- GSS$`Favor preference in hiring blacks`

GSS$AA_Attitudes[GSS$AA_Attitudes == "Strongly oppose pref"] <- 1
GSS$AA_Attitudes[GSS$AA_Attitudes == "Oppose pref"] <- 2
GSS$AA_Attitudes[GSS$AA_Attitudes == "Support pref"] <- 3
GSS$AA_Attitudes[GSS$AA_Attitudes == "Strongly support pref"] <- 4
GSS$AA_Attitudes[GSS$AA_Attitudes == "Don't know" | GSS$AA_Attitudes == "No answer" | GSS$AA_Attitudes == "Not applicable"] <- NA
GSS$AA_Attitudes <- as.numeric(GSS$AA_Attitudes)
table(GSS$AA_Attitudes)

##Whites Hurt by Affirmative Action

###Ensuring missing data did not vary by year

GSS$AA_WhitesHurt_md <- GSS$`Whites hurt by aff. action`

GSS$AA_WhitesHurt_md[GSS$AA_WhitesHurt_md == "Not very likely"] <- 1
GSS$AA_WhitesHurt_md[GSS$AA_WhitesHurt_md == "Somewhat likely"] <- 1
GSS$AA_WhitesHurt_md[GSS$AA_WhitesHurt_md == "Very likely"] <- 1
GSS$AA_WhitesHurt_md[GSS$AA_WhitesHurt_md == "Dont know" | GSS$AA_WhitesHurt_md == "No answer"] <- 0
GSS$AA_WhitesHurt_md <- as.numeric(GSS$AA_WhitesHurt_md)
table(GSS$AA_WhitesHurt_md)
chisq.test(GSS$Year_c,GSS$AA_WhitesHurt_md)

###Recoding dependent measure

GSS$AA_WhitesHurt <- GSS$`Whites hurt by aff. action`

GSS$AA_WhitesHurt[GSS$AA_WhitesHurt == "Not very likely"] <- 1
GSS$AA_WhitesHurt[GSS$AA_WhitesHurt == "Somewhat likely"] <- 2
GSS$AA_WhitesHurt[GSS$AA_WhitesHurt == "Very likely"] <- 3
GSS$AA_WhitesHurt[GSS$AA_WhitesHurt == "Dont know" | GSS$AA_WhitesHurt == "No answer" | GSS$AA_WhitesHurt == "Not applicable"] <- NA
GSS$AA_WhitesHurt <- as.numeric(GSS$AA_WhitesHurt)
table(GSS$AA_WhitesHurt)



# Data Cleaning: Predictor Measures ---------------------------------------

##Survey Year

GSS$Year <- GSS$`Gss year for this respondent`
table(GSS$Year)
GSS$Year <- as.numeric(GSS$Year)

GSS$Year_c <- GSS$Year - 2008
GSS$YearSq_c <- GSS$Year_c*GSS$Year_c

##Respondent Age

GSS$R_Age <- GSS$`Age of respondent`
GSS$R_Age[GSS$R_Age == "Don't know" | GSS$R_Age == "89 or older" | GSS$R_Age == "No answer"] <- NA
table(GSS$R_Age)
GSS$R_Age <- as.numeric(GSS$R_Age)

##Respondent Race

GSS$R_Race <- GSS$`Race of respondent`

##Respondent Sex

GSS$R_Sex <- GSS$`Respondents sex`

GSS$R_Sex[GSS$R_Sex == "Female"] <- 0
GSS$R_Sex[GSS$R_Sex == "Male"] <- 1

GSS$R_Sex <- factor(GSS$R_Sex,
                    levels=c(0,1),
                    labels=c("Female","Male"))

GSS$R_SexNum[GSS$R_Sex == "Female"] <- 0
GSS$R_SexNum[GSS$R_Sex == "Male"] <- 1
GSS$R_SexNum <- as.numeric(GSS$R_SexNum)

##Respondent Education

GSS$R_Education <- GSS$`Highest year of school completed`

GSS$R_Education[GSS$R_Education == "Don't know" | GSS$R_Education == "No answer"] <- NA
GSS$R_Education <- as.numeric(GSS$R_Education)

##Respondent Political Ideology (Liberal-Conservative Scale)

GSS$R_Conservative <- GSS$`Political party affiliation`

GSS$R_Conservative[GSS$R_Conservative == "Strong democrat"] <- 1
GSS$R_Conservative[GSS$R_Conservative == "Not str democrat"] <- 2
GSS$R_Conservative[GSS$R_Conservative == "Ind,near dem"] <- 3
GSS$R_Conservative[GSS$R_Conservative == "Independent"] <- 4
GSS$R_Conservative[GSS$R_Conservative == "Ind,near rep"] <- 5
GSS$R_Conservative[GSS$R_Conservative == "Not str republican"] <- 6
GSS$R_Conservative[GSS$R_Conservative == "Strong republican"] <- 7
GSS$R_Conservative[GSS$R_Conservative == "Don't know" | GSS$R_Conservative == "No answer" | GSS$R_Conservative == "Other party"] <- NA
GSS$R_Conservative <- as.numeric(GSS$R_Conservative)
table(GSS$R_Conservative)


# Standardizing Predictors and Outcomes -----------------------------------

###Respondent Age

m <- mean(GSS$R_Age, na.rm=TRUE)
sd <- sd(GSS$R_Age, na.rm=TRUE)

GSS$R_Age_z <- (GSS$R_Age - m)/sd
describe(GSS$R_Age_z)

###Respondent Education

m <- mean(GSS$R_Education, na.rm=TRUE)
sd <- sd(GSS$R_Education, na.rm=TRUE)

GSS$R_Education_z <- (GSS$R_Education - m)/sd
describe(GSS$R_Education_z)

###Respondent Political Ideology (Liberal-Conservative Scale)

m <- mean(GSS$R_Conservative, na.rm=TRUE)
sd <- sd(GSS$R_Conservative, na.rm=TRUE)

GSS$R_Conservative_z <- (GSS$R_Conservative - m)/sd
describe(GSS$R_Conservative_z)

###Affirmative Action Attitudes

m <- mean(GSS$AA_Attitudes, na.rm=TRUE)
sd <- sd(GSS$AA_Attitudes, na.rm=TRUE)

GSS$AA_Attitudes_z <- (GSS$AA_Attitudes - m)/sd
describe(GSS$AA_Attitudes_z)

###Whites Hurt by Affirmative Action

m <- mean(GSS$AA_WhitesHurt, na.rm=TRUE)
sd <- sd(GSS$AA_WhitesHurt, na.rm=TRUE)

GSS$AA_WhitesHurt_z <- (GSS$AA_WhitesHurt - m)/sd
describe(GSS$AA_WhitesHurt_z)


# Calculating ICC ---------------------------------------------------------

##Affirmative Action Attitudes

nullModel = lmer(AA_Attitudes_z ~ (1|Year_c), data=GSS)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

##Whites Hurt by Affirmative Action

nullModel = lmer(AA_WhitesHurt_z ~ (1|Year_c), data=GSS)
as.data.frame(VarCorr(nullModel)) %>% summarise(ICC = vcov[1]/sum(vcov))

# Data Analysis: Whites Attitudes Toward Affirmative Action ---------------------------------------------------------

##Simple Linear Model

AA_Attitudes_Time <- lm(AA_Attitudes_z ~ Year_c, data=GSS)
summary(AA_Attitudes_Time)
confint(AA_Attitudes_Time)

##Quadratic Model

AA_Attitudes_TimeSq <- lm(AA_Attitudes_z ~ Year_c + YearSq_c, data=GSS)
summary(AA_Attitudes_TimeSq)
confint(AA_Attitudes_TimeSq)

tempdata <- with(GSS, data.frame(Year_c = c(0,2,4,6,8,10),
                                 YearSq_c = c(0,4,16,36,64,100)))

predict(AA_Attitudes_TimeSq, newdata = tempdata, se.fit = TRUE)


##Moderation by Respondent Sex

AA_Attitudes_TimeSqSexInt <- lm(AA_Attitudes_z ~ Year_c*R_Sex + YearSq_c*R_Sex, data=GSS)
summary(AA_Attitudes_TimeSqSexInt)
confint(AA_Attitudes_TimeSqSexInt)

##Moderation by Respondent Age

AA_Attitudes_TimeSqAgeInt <- lm(AA_Attitudes_z ~ Year_c*R_Age_z + YearSq_c*R_Age_z, data=GSS)
summary(AA_Attitudes_TimeSqAgeInt)
confint(AA_Attitudes_TimeSqAgeInt)

##Moderation by Respondent Education

AA_Attitudes_TimeSqEdInt <- lm(AA_Attitudes_z ~ Year_c*R_Education_z + YearSq_c*R_Education_z, data=GSS)
summary(AA_Attitudes_TimeSqEdInt)
confint(AA_Attitudes_TimeSqEdInt)

##Moderation by Respondent Conservativeness

AA_Attitudes_TimeSqConsInt <- lm(AA_Attitudes_z ~ Year_c*R_Conservative_z + YearSq_c*R_Conservative_z, data=GSS)
summary(AA_Attitudes_TimeSqConsInt)
confint(AA_Attitudes_TimeSqConsInt)

##Covariate Model

AA_Attitudes_TimeSqCov <- lm(AA_Attitudes_z ~ Year_c + YearSq_c + R_Sex + R_Age_z + R_Education_z + R_Conservative_z, data=GSS)
summary(AA_Attitudes_TimeSqCov)
confint(AA_Attitudes_TimeSqCov)

# Data Analysis: Whites Hurt by Affirmative Action ---------------------------------------------------------

##Simple Linear Model

AA_WhitesHurt_Time <- lm(AA_WhitesHurt_z ~ Year_c, data=GSS)
summary(AA_WhitesHurt_Time)
confint(AA_WhitesHurt_Time)

tempdata <- with(GSS, data.frame(Year_c = c(0,2,4,6,8,10)))

predict(AA_WhitesHurt_Time, newdata = tempdata, se.fit = TRUE)

##Quadratic Model

AA_WhitesHurt_TimeSq <- lm(AA_WhitesHurt_z ~ Year_c + YearSq_c, data=GSS)
summary(AA_WhitesHurt_TimeSq)
confint(AA_WhitesHurt_TimeSq)

##Moderation by Respondent Sex

AA_WhitesHurt_TimeSexInt <- lm(AA_WhitesHurt_z ~ Year_c*R_Sex, data=GSS)
summary(AA_WhitesHurt_TimeSexInt)
confint(AA_WhitesHurt_TimeSexInt)

##Moderation by Respondent Age

AA_WhitesHurt_TimeAgeInt <- lm(AA_WhitesHurt_z ~ Year_c*R_Age_z, data=GSS)
summary(AA_WhitesHurt_TimeAgeInt)
confint(AA_WhitesHurt_TimeAgeInt)

##Moderation by Respondent Education

AA_WhitesHurt_TimeEdInt <- lm(AA_WhitesHurt_z ~ Year_c*R_Education_z, data=GSS)
summary(AA_WhitesHurt_TimeEdInt)
confint(AA_WhitesHurt_TimeEdInt)

##Moderation by Respondent Conservativeness

AA_WhitesHurt_TimeConsInt <- lm(AA_WhitesHurt_z ~ Year_c*R_Conservative_z, data=GSS)
summary(AA_WhitesHurt_TimeConsInt)
confint(AA_WhitesHurt_TimeConsInt)

##Covariate Model

AA_WhitesHurt_TimeCov <- lm(AA_WhitesHurt_z ~ Year_c + R_Sex + R_Age_z + R_Education_z + R_Conservative_z, data=GSS)
summary(AA_WhitesHurt_TimeCov)
confint(AA_WhitesHurt_TimeCov)


#Saving Data Output


