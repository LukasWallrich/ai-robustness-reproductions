###########################################################################
#### Social Status and the Moral Acceptance of Artificial Intelligence ####
###########################################################################

## Authors:
# Patrick Schenk, University of Lucerne
# Vanessa Mueller, University of Lucerne
# Luca Keiser, GFS Bern

# Lucerne, 9/20/2024

## Please do not use this code or the corresponding data without permission from the authors
## Corresponding author: Patrick Schenk, patrick.schenk@unilu.ch


# Packages ####
library(tidyverse)
library(mice)
library(lme4)
library(lmerTest)
library(broom.mixed)
library(carEx)
library(parameters)

# please consult the following page if you have problems installing the CarEx package: https://rdrr.io/rforge/carEx/


# Load data ####
df_AI_mi <- read_rds(here::here("data", "data_social_status_AI_schenk_mueller_keiser.rds"))




# MI ####
init = mice(df_AI_mi, maxit=0)
meth = init$method
pred = init$predictorMatrix




# Methods ####
meth[c("status_high", "outcome_neg", "transp_yes", "bias_yes")]="logreg"
meth[c("country_rec", "situation",
       "entity", "ant_gender")]="polyreg"

# Impute ####
set.seed(20)
MI_data <- mice(df_AI_mi, method=meth, maxit=10, predictorMatrix=pred, m=10)






# Compute variables  #####

# Convert to Long  #####
MI_data_backup <- MI_data
MI_long <- complete(MI_data, action='long', include=TRUE)


# Generate new variable  #####

# Entity (3 dummies)
MI_long <- MI_long %>%
  mutate(ent_hum = ifelse(entity == "E3", yes = 1, no = 0),
         ent_ai = ifelse(entity == "E2", yes = 1, no = 0),
         ent_cp = ifelse(entity == "E1", yes = 1, no = 0)
  )

# Gender & Anthro (3 dummies)
MI_long <- MI_long %>%
  mutate(serialnr = ifelse(ant_gender == "A1", yes = 1, no = 0),
         agent_male = ifelse(ant_gender == "A2", yes = 1, no = 0),
         agent_female = ifelse(ant_gender == "A3", yes = 1, no = 0)
  )

# Situation (3 dummies)
MI_long <- MI_long %>%
  mutate(sit_med = ifelse(situation == "S1", yes = 1, no = 0),
         sit_job = ifelse(situation == "S2", yes = 1, no = 0),
         sit_jour = ifelse(situation == "S3", yes = 1, no = 0)
  )

# Gender
MI_long <- MI_long %>%
  mutate(gender_male = ifelse(gender == 2, yes = 1, no = 0),
         gender_female = ifelse(gender == 1, yes = 1, no = 0),
         gender_other = ifelse(gender == 3, yes = 1, no = 0))

# Country
MI_long <- MI_long %>%
  mutate(country_ger = ifelse(country_rec == 1 , yes = 1, no = 0),
         country_swiaut = ifelse(country_rec == 2 , yes = 1, no = 0),
         country_eu = ifelse(country_rec == 3 , yes = 1, no = 0),
         country_noneu = ifelse(country_rec == 4 , yes = 1, no = 0)
  )

# Household net equivalence income
MI_long <- MI_long %>%
  mutate(hhincome = income_ppp/sqrt(hh_groesse))


# Change remaining scale levels to numeric  #####

MI_long <- MI_long %>%
  mutate(across(c(rowid, entity, situation, ant_gender, status_high, outcome_neg, transp_yes, bias_yes,
                  country_rec), as.numeric))



# Convert back to Mids  #####
MI_data <- as.mids(MI_long)


# Save MI dataset  #####
write_rds(x = MI_data, file = here::here("data", "data_social_status_AI_schenk_mueller_keiser_MI.rds"))


# Define subgroups ####
MI_data_cp <- filter(MI_data, ent_cp==1)
MI_data_ai <- filter(MI_data, ent_ai==1)
MI_data_hum <- filter(MI_data, ent_hum==1)


# Functions ####
f.output <- function(pdigits=3){
  output <- format(summary(pool(fit)), digits=2, nsmall = 2, scientific = FALSE)
  output$estimate <- as.numeric(output$estimate)
  output$std.error <- as.numeric(output$std.error)
  output$statistic <- as.numeric(output$statistic)
  output$p.value <- as.numeric(output$p.value)
  output$p.value <- round(output$p.value, digits=pdigits)
  output$estimate <- round(output$estimate, digits=2)
  output$std.error <- round(output$std.error, digits=2)
  output$statistic <- round(output$statistic, digits=2)
  output = subset(output, select = -c(df) )
  output_temp <<- output
  output
}


# Table 3: Model 1 #####
fit <- with(MI_data,lmer(acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
                                status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                                gender_male + gender_other + education_years + age + hhincome +
                                country_ger + country_swiaut + vignette_order + (1|rowid)))
invisible(f.output(4))
output_1 <- output_temp
results_ci <- summary(pool(fit), conf.int = TRUE)
fit.pool <- pool(fit)
aic_m1 <- mean(fit.pool$glanced$AIC)

hyptest.humcp <- linearHypothesis(fit,"ent_hum = ent_cp")
hyptest.maleserial <- linearHypothesis(fit,"agent_male = serialnr")



# Table 3: Model 2 #####
fit <- with(MI_data_ai,lmer(acceptance ~ agent_male + serialnr +
                              status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                              gender_male + gender_other + education_years + age + hhincome +
                              country_ger + country_swiaut + vignette_order + (1|rowid)))
invisible(f.output(4))
output_2 <- output_temp
results_ci <- summary(pool(fit), conf.int = TRUE)
hyptest.maleserial <- linearHypothesis(fit,"agent_male = serialnr")


## Table 3: Model 3 #####
fit <- with(MI_data_cp,lmer(acceptance ~ agent_male + serialnr +
                                   status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                                   gender_male + gender_other + education_years + age + hhincome +
                                   country_ger + country_swiaut + vignette_order + (1|rowid)))
invisible(f.output(5))
output_3 <- output_temp
results_ci <- summary(pool(fit), conf.int = TRUE)
hyptest.maleserial <- linearHypothesis(fit,"agent_male = serialnr")


# Table 3: Model 4 #####
fit <- with(MI_data_hum,lmer(acceptance ~ agent_male + status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                               gender_male + gender_other + education_years + age + hhincome +
                               country_ger + country_swiaut + vignette_order + (1|rowid)))
invisible(f.output(3))
output_4 <- output_temp
results_ci <- summary(pool(fit), conf.int = TRUE)


# Table 3: Model 5: Interaction model Organizational Status #####
fit <- with(MI_data,lmer(acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
                           status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                           gender_male + gender_other + education_years + age + hhincome +
                           country_ger + country_swiaut + vignette_order +
                           ent_hum:status_high + ent_cp:status_high + (1|rowid)))
invisible(f.output(4))
output_5 <- output_temp
results_ci <- summary(pool(fit), conf.int = TRUE)
fit.pool <- pool(fit)
aic_m5 <- mean(fit.pool$glanced$AIC)


# Model 6 in Appendix #####
fit <- with(MI_data_hum,lmer(acceptance ~  agent_male +  +
                           status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                           gender_male + gender_other + education_years +
                           vignette_order + (1|rowid)))
invisible(f.output(4))
output_6 <- output_temp
results_ci <- summary(pool(fit), conf.int = TRUE)
fit.pool <- pool(fit)
aic_m6 <- mean(fit.pool$glanced$AIC)




# Collect models #####
df_list <- list(output_1, output_2, output_3, output_4, output_5)
allmodels <- df_list %>% reduce(full_join, by='term')

write.csv(x = allmodels, file = here::here("results", "allmodels_tab1.csv"))


df_list <- list(output_6)
allmodels <- df_list %>% reduce(full_join, by='term')

write.csv(x = allmodels, file = here::here("results", "allmodels_tabA1.csv"))




# Robustness Response-Time: Interaction effects with status dimensions #####
fit <- with(MI_data,lmer(acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
                           status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                           gender_male + gender_other + education_years + age + hhincome +
                           country_ger + country_swiaut + vignette_order + timer_page_submit +
                           timer_page_submit:status_high + timer_page_submit:ent_hum +
                           ent_cp:timer_page_submit + agent_male:timer_page_submit +
                           serialnr:timer_page_submit + (1|rowid)))
invisible(f.output(3))


fit <- with(MI_data_ai,lmer(acceptance ~ agent_male + serialnr +
                              status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                              gender_male + gender_other + education_years + age + hhincome +
                              country_ger + country_swiaut + vignette_order + timer_page_submit +
                              timer_page_submit:status_high + agent_male:timer_page_submit +
                              serialnr:timer_page_submit + (1|rowid)))
invisible(f.output(3))


fit <- with(MI_data_cp,lmer(acceptance ~ agent_male + serialnr +
                              status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                              gender_male + gender_other + education_years + age + hhincome +
                              country_ger + country_swiaut + vignette_order + timer_page_submit +
                              timer_page_submit:status_high + agent_male:timer_page_submit +
                              serialnr:timer_page_submit +(1|rowid)))
invisible(f.output(3))


fit <- with(MI_data_hum,lmer(acceptance ~ agent_male +
                               status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                               gender_male + gender_other + education_years + age + hhincome +
                               country_ger + country_swiaut + vignette_order + timer_page_submit +
                               timer_page_submit:status_high + agent_male:timer_page_submit  + (1|rowid)))
invisible(f.output(3))



# Robustness Order: Interaction effects with status dimensions #####
fit <- with(MI_data,lmer(acceptance ~ ent_hum + ent_cp + agent_male + serialnr +
                           status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                           gender_male + gender_other + education_years + age + hhincome +
                           country_ger + country_swiaut + vignette_order + timer_page_submit  +
                           vignette_order:status_high + vignette_order:ent_hum +
                           ent_cp:vignette_order + agent_male:vignette_order +
                           serialnr:vignette_order + (1|rowid)))
invisible(f.output(3))


fit <- with(MI_data_ai,lmer(acceptance ~ agent_male + serialnr +
                              status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                              gender_male + gender_other + education_years + age + hhincome +
                              country_ger + country_swiaut + vignette_order + timer_page_submit  +
                              vignette_order:status_high + agent_male:vignette_order +
                              serialnr:vignette_order + (1|rowid)))
invisible(f.output(3))


fit <- with(MI_data_cp,lmer(acceptance ~ agent_male + serialnr +
                              status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                              gender_male + gender_other + education_years + age + hhincome +
                              country_ger + country_swiaut + vignette_order + timer_page_submit  +
                              vignette_order:status_high + agent_male:vignette_order +
                              serialnr:vignette_order  +(1|rowid)))
invisible(f.output(3))


fit <- with(MI_data_hum,lmer(acceptance ~ agent_male +
                               status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                               gender_male + gender_other + education_years + age + hhincome +
                               country_ger + country_swiaut + vignette_order + timer_page_submit  +
                               vignette_order:status_high + agent_male:vignette_order
                               +(1|rowid)))
invisible(f.output(3))



# Figure 2: Tie Fighter Plot #####

# set theme for plotting
theme_set(theme_classic())

# create model output function
f.output <- function(model, pdigits = 3){
  output <- format(summary(pool(model)),
                   digits = 2,
                   nsmall = 2,
                   scientific = FALSE)
  output$estimate <- as.numeric(output$estimate)
  output$std.error <- as.numeric(output$std.error)
  output$statistic <- as.numeric(output$statistic)
  output$p.value <- as.numeric(output$p.value)
  output$p.value <- round(output$p.value,
                          digits=pdigits)
  output$estimate <- round(output$estimate,
                           digits = 2)
  output$std.error <- round(output$std.error,
                            digits = 2)
  output$statistic <- round(output$statistic,
                            digits = 2)
  output = subset(output, select = -c(df) )
  output_temp <<- output
  output
}


# models by entitiy for graph (same as above) ####
# CP
model_cp <- with(MI_data_cp,lmer(acceptance ~ agent_male + serialnr +
                                   status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                                   gender_male + gender_other + education_years + age + hhincome +
                                   country_ger + country_swiaut + vignette_order + (1|rowid)))
invisible(f.output(model = model_cp,
         pdigits = 3))


# AI
model_ai <- with(MI_data_ai,lmer(acceptance ~ agent_male + serialnr +
                                   status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                                   gender_male + gender_other + education_years + age + hhincome +
                                   country_ger + country_swiaut + vignette_order + (1|rowid)))
invisible(f.output(model_ai))


#human
model_human <- with(MI_data_hum,lmer(acceptance ~ agent_male + status_high + outcome_neg + transp_yes + bias_yes + sit_med + sit_job +
                                       gender_male + gender_other + education_years + age + hhincome +
                                       country_ger + country_swiaut + vignette_order + (1|rowid)))

invisible(f.output(model = model_human,
         pdigits = 3))


# combine models
model_cp_plot <- summary(pool(model_cp),
                         conf.int = TRUE) %>%
  mutate(term = paste0(term, "_CP"))

model_ai_plot <- summary(pool(model_ai),
                         conf.int = TRUE) %>%
  mutate(term = paste0(term, "_AI"))

model_human_plot <- summary(pool(model_human),
                            conf.int = TRUE) %>%
  mutate(term = paste0(term, "_Human"))

model_by_entity_combined <- model_cp_plot %>%
  bind_rows(model_ai_plot) %>%
  bind_rows(model_human_plot) %>%
  as_tibble()

# prepare data
model_by_entity_combined_plot <- model_by_entity_combined %>%
  # calculate CI
  mutate(conf.int.low = `2.5 %`,
         conf.int.high = `97.5 %`) %>%
  # select variables
  filter(term %in% c("agent_male_CP", "agent_male_AI", "agent_male_Human",
                     "serialnr_CP", "serialnr_AI",
                     "status_high_CP", "status_high_AI", "status_high_Human",
                     "outcome_neg_CP", "outcome_neg_AI", "outcome_neg_Human",
                     "bias_yes_CP", "bias_yes_AI", "bias_yes_Human",
                     "transp_yes_CP", "transp_yes_AI", "transp_yes_Human",
                     "sit_med_CP", "sit_med_AI", "sit_med_Human",
                     "sit_job_CP", "sit_job_AI", "sit_job_Human")) %>%
  # create group variable
  add_row(term = " ") %>%
  add_row(term = "  ") %>%
  add_row(term = "   ") %>%
  add_row(term = "    ") %>%
  add_row(term = "     ") %>%
  add_row(term = "      ") %>%
  add_row(term = "       ") %>%
  # rename
  mutate(term = case_when(
    term == "agent_male_CP" ~ "Male Gender Framing - CP",
    term == "agent_male_AI" ~ "Male Gender Framing - AI",
    term == "agent_male_Human" ~ "Male Gender Framing - Human",

    term == "serialnr_CP" ~ "Functional Framing - CP",
    term == "serialnr_AI" ~ "Functional Framing - AI",

    term == "status_high_CP" ~ "Organizational Status - CP",
    term == "status_high_AI" ~ "Organizational Status - AI",
    term == "status_high_Human" ~ "Organizational Status - Human",

    term == "outcome_neg_CP" ~ "Negative Outcome - CP",
    term == "outcome_neg_AI" ~ "Negative Outcome - AI",
    term == "outcome_neg_Human" ~ "Negative Outcome - Human",

    term == "bias_yes_CP" ~ "Bias - CP",
    term == "bias_yes_AI" ~ "Bias - AI",
    term == "bias_yes_Human" ~ "Bias - Human",

    term == "transp_yes_CP" ~ "Transparency - CP",
    term == "transp_yes_AI" ~ "Transparency - AI",
    term == "transp_yes_Human" ~ "Transparency - Human",

    term == "sit_med_CP" ~ "Situation: Diagnosis - CP",
    term == "sit_med_AI" ~ "Situation: Diagnosis - AI",
    term == "sit_med_Human" ~ "Situation: Diagnosis - Human",

    term == "sit_job_CP" ~ "Situation: Recruitment - CP",
    term == "sit_job_AI" ~ "Situation: Recruitment - AI",
    term == "sit_job_Human" ~ "Situation: Recruitment - Human",

    term == " " ~ " ",
    term == "  " ~ "  ",
    term == "   " ~ "   ",
    term == "    " ~ "    ",
    term == "     " ~ "     ",
    term == "      " ~ "      ",
    term == "       " ~ "       "
  )) %>%
  # reorder
  mutate(term = fct_relevel(term,
                            "Situation: Recruitment - Human",
                            "Situation: Recruitment - CP",
                            "Situation: Recruitment - AI",
                            "       ",
                            "Situation: Diagnosis - Human",
                            "Situation: Diagnosis - CP",
                            "Situation: Diagnosis - AI",
                            "      ",
                            "Transparency - Human",
                            "Transparency - CP",
                            "Transparency - AI",
                            "     ",
                            "Bias - Human",
                            "Bias - CP",
                            "Bias - AI",
                            "    ",
                            "Negative Outcome - Human",
                            "Negative Outcome - CP",
                            "Negative Outcome - AI",
                            "  ",
                            "Functional Framing - CP",
                            "Functional Framing - AI",
                            " ",
                            "Male Gender Framing - Human",
                            "Male Gender Framing - CP",
                            "Male Gender Framing - AI",
                            "   ",
                            "Organizational Status - Human",
                            "Organizational Status - CP",
                            "Organizational Status - AI"
  ))


p2 <- model_by_entity_combined_plot %>%
  ggplot(aes(estimate, term)) +
  geom_vline(xintercept = 0,
             lty = 2) +
  geom_hline(yintercept = "  ",
             linewidth = 0.5) +
  geom_hline(yintercept = "      ",
             linewidth = 0.5) +
  geom_point(size = 2) +
  geom_point() +
  geom_errorbarh(aes(xmin = `2.5 %`,
                     xmax = `97.5 %`),
                 height = 0.3,
                 alpha = 0.6) +
  expand_limits(x = c(-2, 1)) +
  labs(x = "\nEffect Size\n",
       y = "") +
  theme(axis.ticks.y = element_blank()) +
  theme(title = element_blank()) +
  theme(axis.text.x = element_text(colour = "black", size=12, margin=margin(t=5))) +
  theme(axis.text.y = element_text(colour = "black", margin=margin(r=13))) +
  theme(strip.background = element_rect(fill = "grey")) +
  coord_equal(ratio = 0.22) +
  theme(plot.title = element_text(size = 15),
        axis.text.y = element_text(size = 13),
        axis.title.x = element_text(size = 13))


ggsave(filename = here::here("results", "coefficientplot_fig2.pdf"),
       plot = p2,
       width = 8,
       height = 11)

ggsave(filename = here::here("results", "coefficientplot_fig2.png"),
       plot = p2,
       width = 8,
       height = 11)
