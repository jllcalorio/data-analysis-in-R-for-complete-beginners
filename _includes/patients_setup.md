This page uses the `df` data frame from **Reading and Loading Data**. If you are starting a new R session, run this first:

```r
library(readr)
library(dplyr)
library(ggplot2)

df <- read_csv("https://raw.githubusercontent.com/jllcalorio/data-analysis-in-R-for-complete-beginners/main/sample_patients.csv")
{% if include.glucose_category %}
# Created on "Data Filtering and Transformation"
df <- df |>
  mutate(
    Glucose_Category = case_when(
      Glucose <= 100 ~ "Normal",
      Glucose <= 125 ~ "Prediabetes",
      Glucose <= 200 ~ "Diabetes",
      TRUE           ~ "Critical"
    )
  )
{% endif %}```
