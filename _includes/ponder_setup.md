Run this at the start of every R session in this section. It loads the packages, reads the trial data, and creates the extra columns we use. It is explained step by step on **Getting Ready: pondeR and the Trial Dataset**.

```r
library(pondeR)
library(dplyr)
library(tidyr)
library(readr)
library(ggplot2)

trial <- read_csv("https://raw.githubusercontent.com/jllcalorio/data-analysis-in-R-for-complete-beginners/main/data/hypertension_trial.csv")

trial <- trial |>
  mutate(
    arm               = factor(arm, levels = c("Placebo", "Drug A", "Drug B")),
    sbp_change        = sbp_week12 - sbp_baseline,
    controlled_week4  = if_else(sbp_week4  < 140, "Yes", "No"),
    controlled_week12 = if_else(sbp_week12 < 140, "Yes", "No")
  )
```
