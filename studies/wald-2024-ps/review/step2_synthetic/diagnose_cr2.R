#!/usr/bin/env Rscript
suppressPackageStartupMessages({
  library(clubSandwich)
  library(sandwich)
})

# Reproduce why Satterthwaite df was ~1.08 in binomial cloglog GLM with as.factor(State) clustered by State!
set.seed(123)
N <- 5000
states <- sprintf("S%02d", 1:50)
df <- data.frame(
  State = rep(states, each = N / 50),
  Gender = rbinom(N, 1, 0.10),
  E = sample(1:30, N, replace = TRUE),
  x = rnorm(N),
  stringsAsFactors = FALSE
)
df$E2 <- df$E^2
eta <- -3.0 - 1.4 * df$Gender + 0.15 * df$E - 0.005 * df$E2 + 0.25 * df$Gender * df$E - 0.008 * df$Gender * df$E2 + 0.3 * df$x
df$y <- rbinom(N, 1, 1 - exp(-exp(eta)))

# 1. WITH as.factor(State) + cluster = State
g_fe <- glm(y ~ Gender * E2 + Gender * E + x + as.factor(State), data = df, family = binomial("cloglog"))
V_fe_cr2 <- clubSandwich::vcovCR(g_fe, cluster = df$State, type = "CR2")
ct_fe <- clubSandwich::coef_test(g_fe, vcov = V_fe_cr2, test = "Satterthwaite")
cat("=== 1. cloglog WITH as.factor(State), cluster = State ===\n")
print(ct_fe[c("Gender", "Gender:E", "x"), ])

# 2. WITHOUT as.factor(State), cluster = State
g_nofe <- glm(y ~ Gender * E2 + Gender * E + x, data = df, family = binomial("cloglog"))
V_nofe_cr2 <- clubSandwich::vcovCR(g_nofe, cluster = df$State, type = "CR2")
ct_nofe <- clubSandwich::coef_test(g_nofe, vcov = V_nofe_cr2, test = "Satterthwaite")
cat("\n=== 2. cloglog WITHOUT as.factor(State), cluster = State ===\n")
print(ct_nofe[c("Gender", "Gender:E", "x"), ])

# 3. Linear model WITH as.factor(State), cluster = State (for comparison)
m_lm <- lm(y ~ Gender * E2 + Gender * E + x + as.factor(State), data = df)
V_lm_cr2 <- clubSandwich::vcovCR(m_lm, cluster = df$State, type = "CR2")
ct_lm <- clubSandwich::coef_test(m_lm, vcov = V_lm_cr2, test = "Satterthwaite")
cat("\n=== 3. OLS lm WITH as.factor(State), cluster = State ===\n")
print(ct_lm[c("Gender", "Gender:E", "x"), ])

# 4. cloglog WITH as.factor(State), WITHOUT zero-event female truncation vs WITH zero-event female truncation (E>20)
df2 <- df
df2$y[df2$Gender == 1 & df2$E > 20] <- 0L
g_fe2 <- glm(y ~ Gender * E2 + Gender * E + x + as.factor(State), data = df2, family = binomial("cloglog"))
V_fe2_cr2 <- clubSandwich::vcovCR(g_fe2, cluster = df2$State, type = "CR2")
ct_fe2 <- clubSandwich::coef_test(g_fe2, vcov = V_fe2_cr2, test = "Satterthwaite")
cat("\n=== 4. cloglog WITH as.factor(State) + 0 female events > 20 yrs, cluster = State ===\n")
print(ct_fe2[c("Gender", "Gender:E", "x"), ])

# 5. Check what happens when ONE state has 0 events (separated State FE!)
df3 <- df
df3$y[df3$State == "S50"] <- 0L
g_fe3 <- glm(y ~ Gender * E2 + Gender * E + x + as.factor(State), data = df3, family = binomial("cloglog"))
V_fe3_cr2 <- clubSandwich::vcovCR(g_fe3, cluster = df3$State, type = "CR2")
ct_fe3 <- clubSandwich::coef_test(g_fe3, vcov = V_fe3_cr2, test = "Satterthwaite")
cat("\n=== 5. cloglog WITH 1 separated State FE (0 events in S50), cluster = State ===\n")
print(ct_fe3[c("Gender", "Gender:E", "x"), ])
