#Diversity Ideologies & White Resistance
#Meta-Analysis Script Compilation

#Loading Relevant Libraries

library(readxl)

#Reading Data Files

WR2 <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data.xlsx", sheet = 1)
WR3 <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data.xlsx", sheet = 2)
WR4 <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data.xlsx", sheet = 3)
WR5 <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data.xlsx", sheet = 4)
WR6 <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data.xlsx", sheet = 5)
WR6p <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data.xlsx", sheet = 6)
WR7 <- read_excel("~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Aggregate Data.xlsx", sheet = 7)

#Creating ID Variables

WR2$ID <- c(1:199)
WR3$ID <- c(1:258)
WR4$ID <- c(1:401)
WR5$ID <- c(1:365)
WR6$ID <- c(1:324)
WR6p$ID <- c(1:123)
WR7$ID <- c(1:322)

#Combining Files

WR <- rbind(WR2,WR3,WR4,WR5,WR6,WR6p,WR7)

# Data Cleaning -----------------------------------------------------------

##Creating Study as Random Factor

WR$Study <- as.factor(WR$Study)
table(WR$Study)

##Dummy-Coding with Multicultural as Reference Group

WR$Diversity.f <- NA
WR$Diversity.f[WR$Diversity == "CB"] <- 1
WR$Diversity.f[WR$Diversity == "MC"] <- 2
WR$Diversity.f[WR$Diversity == "AIM"] <- 3
WR$Diversity.f[WR$Diversity == "Control"] <- 4
WR$Diversity.f[WR$Diversity == "STO"] <- 5
WR$Diversity.f[WR$Diversity == "EMC"] <- 6
WR$Diversity.f <- as.factor(WR$Diversity.f)

contrasts(WR$Diversity.f) <- contr.treatment(6, base = 1)
table(WR$Diversity.f)

##Creating Factor for Coworker Race

WR$CoworkerRace.f <- NA
WR$CoworkerRace.f[WR$CoworkerRace == "White"] <- -0.5
WR$CoworkerRace.f[WR$CoworkerRace == "Black"] <- 0.5
WR$CoworkerRace.f <- as.factor(WR$CoworkerRace.f)
table(WR$CoworkerRace.f)

##Creating Factor for Participant Gender

WR$Gender.f <- NA
WR$Gender.f[WR$Gender == "Female"] <- -0.5
WR$Gender.f[WR$Gender == "Male"] <- 0.5
WR$Gender.f <- as.factor(WR$Gender.f)
table(WR$Gender.f)

##Removing Subfiles

rm(WR2)
rm(WR3)
rm(WR4)
rm(WR5)
rm(WR6)
rm(WR6p)
rm(WR7)

#Saving Data

write.csv(WR, file="~/Dropbox/Research/Diversity Ideologies & White Resistance SJC8/Open Materials/Data and Analysis Scripts/Meta-Analysis/WR+DE Meta-Analysis Data (9.14.19).csv")
