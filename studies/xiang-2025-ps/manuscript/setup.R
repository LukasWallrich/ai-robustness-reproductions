# Shared setup for manuscript.qmd and supplement.qmd. Strict: a missing input stops the render.
source("quarto_helpers.R")
load_repro_bundle("..")
source("report_helpers.R")
knitr::opts_chunk$set(echo = FALSE)
