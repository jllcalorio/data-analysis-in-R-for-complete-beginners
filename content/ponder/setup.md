---
section: Data Analysis with pondeR
nav_order: 1
title: "Getting Ready: pondeR and the Trial Dataset"
topics: install, read data, factors, data checks
---

Every analysis starts the same way: **load your tools, read your data, and look at it before you test anything.**

{% capture text %}
| Column | Description | Type |
|:--|:--|:--|
| `patient_id` | Patient code (P001 to P120) | text |
| `arm` | Treatment arm: Placebo, Drug A, or Drug B | categorical |
| `sex` | Female or Male | categorical |
| `age` | Age in years | numeric |
| `smoker` | Current smoker: Yes or No | categorical |
| `bmi` | Body mass index (kg/m²); **3 values are missing** | numeric |
| `sbp_baseline` | Systolic blood pressure at the start (mmHg) | numeric |
| `sbp_week4` | Systolic blood pressure at week 4 (mmHg) | numeric |
| `sbp_week12` | Systolic blood pressure at week 12 (mmHg) | numeric |
| `hr_week12` | Heart rate at week 12 (beats per minute) | numeric |
| `crp_baseline` | C-reactive protein at the start (mg/L) | numeric |
| `crp_week12` | C-reactive protein at week 12 (mg/L) | numeric |
| `dizziness` | Reported dizziness during the trial: Yes or No | categorical |
| `dry_cough` | Reported dry cough during the trial: Yes or No | categorical |

Each row is **one patient**. This is called **wide format**: the three blood-pressure measurements of a patient sit side by side in one row.
{% endcapture %}
{% include question.html header="Meet the dataset" text=text %}

{% capture text %}
Install pondeR once (see the **[introduction](intro.html)** to this section), then load the packages at the start of every session:

```r
library(pondeR)   # statistics, tables and figures
library(dplyr)    # data manipulation (mutate, filter, select)
library(tidyr)    # reshaping data (pivot_longer)
library(readr)    # reading CSV files
library(ggplot2)  # extra plots and plot customization
```
{% endcapture %}
{% include question.html header="Step 1: Load the packages" text=text %}

{% capture text %}
You can read the CSV file **directly from the internet**, so there is nothing to download:

```r
trial <- read_csv("https://raw.githubusercontent.com/jllcalorio/data-analysis-in-R-for-complete-beginners/main/data/hypertension_trial.csv")
```

```r
Rows: 120 Columns: 14
── Column specification ────────────────────────────────────────────────────────
Delimiter: ","
chr (6): patient_id, arm, sex, smoker, dizziness, dry_cough
dbl (8): age, bmi, sbp_baseline, sbp_week4, sbp_week12, hr_week12, crp_basel...

ℹ Use `spec()` to retrieve the full column specification for this data.
ℹ Specify the column types or set `show_col_types = FALSE` to quiet this message.
```

This is just a message describing the columns. It is not an error.

💡 *No internet at the venue?* [Download hypertension_trial.csv](https://raw.githubusercontent.com/jllcalorio/data-analysis-in-R-for-complete-beginners/main/data/hypertension_trial.csv) (right-click, **Save link as...**), put it in your working directory, and use `read_csv("hypertension_trial.csv")` instead.

Take a first look with `glimpse()`:

```r
glimpse(trial)
```

```r
Rows: 120
Columns: 14
$ patient_id   <chr> "P001", "P002", "P003", "P004", "P005", "P006", "P007", "…
$ arm          <chr> "Placebo", "Placebo", "Placebo", "Placebo", "Placebo", "P…
$ sex          <chr> "Male", "Male", "Male", "Female", "Male", "Female", "Fema…
$ age          <dbl> 47, 75, 54, 37, 60, 70, 48, 45, 50, 62, 59, 54, 48, 57, 6…
$ smoker       <chr> "No", "No", "No", "No", "Yes", "No", "No", "No", "Yes", "…
$ bmi          <dbl> 30.1, 28.9, 33.3, 31.0, 32.0, 21.5, 26.4, 28.4, 20.1, 23.…
$ sbp_baseline <dbl> 145, 170, 169, 150, 150, 145, 144, 154, 143, 137, 152, 16…
$ sbp_week4    <dbl> 144, 176, 161, 148, 157, 149, 151, 151, 141, 129, 152, 15…
$ sbp_week12   <dbl> 144, 162, 168, 142, 134, 143, 147, 155, 140, 140, 147, 16…
$ hr_week12    <dbl> 78, 77, 65, 74, 65, 86, 75, 70, 75, 65, 74, 72, 74, 65, 7…
$ crp_baseline <dbl> 5.8, 2.4, 2.5, 4.0, 5.7, 1.6, 2.3, 4.4, 0.9, 9.1, 1.9, 1.…
$ crp_week12   <dbl> 3.1, 3.1, 5.4, 4.5, 6.4, 1.5, 2.2, 4.6, 1.3, 5.8, 2.0, 2.…
$ dizziness    <chr> "Yes", "No", "No", "Yes", "No", "No", "No", "No", "No", "…
$ dry_cough    <chr> "No", "No", "No", "No", "No", "No", "No", "No", "Yes", "N…
```
{% endcapture %}
{% include question.html header="Step 2: Read the data" text=text %}

{% capture text %}
We make **four small changes** with `mutate()`, which you learned in **[Data Filtering and Transformation](../data%20analysis/filter_transform.html)**:

```r
trial <- trial |>
  mutate(
    arm               = factor(arm, levels = c("Placebo", "Drug A", "Drug B")),
    sbp_change        = sbp_week12 - sbp_baseline,
    controlled_week4  = if_else(sbp_week4  < 140, "Yes", "No"),
    controlled_week12 = if_else(sbp_week12 < 140, "Yes", "No")
  )
```

1. **`arm` becomes a factor** with Placebo first. R sorts text alphabetically (Drug A, Drug B, Placebo), but we want **Placebo** to be the first group, so tables and plots show it first and regression models use it as the **reference group**.
2. **`sbp_change`** is the change in blood pressure after 12 weeks. Negative values mean blood pressure **went down**.
3. **`controlled_week4`** and **`controlled_week12`** say whether blood pressure was **controlled** (below 140 mmHg) at each visit.

```r
levels(trial$arm)
```

```r
[1] "Placebo" "Drug A"  "Drug B" 
```

```r
trial |>
  select(patient_id, arm, sbp_baseline, sbp_week12, sbp_change, controlled_week12) |>
  head()
```

```r
# A tibble: 6 × 6
  patient_id arm     sbp_baseline sbp_week12 sbp_change controlled_week12
  <chr>      <fct>          <dbl>      <dbl>      <dbl> <chr>            
1 P001       Placebo          145        144         -1 No               
2 P002       Placebo          170        162         -8 No               
3 P003       Placebo          169        168         -1 No               
4 P004       Placebo          150        142         -8 No               
5 P005       Placebo          150        134        -16 Yes              
6 P006       Placebo          145        143         -2 No               
```
{% endcapture %}
{% include question.html header="Step 3: Prepare the variables" text=text %}

{% capture text %}
pondeR has small helper functions that answer common questions about a dataset.

**Is anything missing?**

```r
has_na(trial)
```

```r
[1] TRUE
```

Yes. Find out **where** with base R:

```r
colSums(is.na(trial))
```

```r
       patient_id               arm               sex               age 
                0                 0                 0                 0 
           smoker               bmi      sbp_baseline         sbp_week4 
                0                 3                 0                 0 
       sbp_week12         hr_week12      crp_baseline        crp_week12 
                0                 0                 0                 0 
        dizziness         dry_cough        sbp_change  controlled_week4 
                0                 0                 0                 0 
controlled_week12 
                0 
```

Three patients have no BMI recorded. pondeR handles missing values for you: each analysis simply leaves out the patients with missing values **for the variables in that analysis**, and its tables report how many were missing.

**Which columns are numeric, and which are categorical?**

```r
names(select_numvars(trial))
names(select_catvars(trial))
```

```r
[1] "age"          "bmi"          "sbp_baseline" "sbp_week4"    "sbp_week12"  
[6] "hr_week12"    "crp_baseline" "crp_week12"   "sbp_change"  

[1] "patient_id"        "arm"               "sex"              
[4] "smoker"            "dizziness"         "dry_cough"        
[7] "controlled_week4"  "controlled_week12"
```

This matters because **the type of variable decides the type of test**: numeric outcomes are compared with t-tests and ANOVA, while categorical outcomes are compared with chi-square tests.
{% endcapture %}
{% include question.html header="Step 4: Check the data" text=text %}

{% capture text %}
Use `count()` from `dplyr` to answer these:

1. How many patients are in each treatment arm?
2. How many men and women are in each arm?
3. Which patients have a missing BMI, and in which arm are they?
{% endcapture %}
{% capture solution %}
```r
# 1. Patients per arm
count(trial, arm)
```

```r
# A tibble: 3 × 2
  arm         n
  <fct>   <int>
1 Placebo    40
2 Drug A     40
3 Drug B     40
```

```r
# 2. Sex within each arm
trial |> count(arm, sex)
```

```r
# A tibble: 6 × 3
  arm     sex        n
  <fct>   <chr>  <int>
1 Placebo Female    20
2 Placebo Male      20
3 Drug A  Female    17
4 Drug A  Male      23
5 Drug B  Female    21
6 Drug B  Male      19
```

```r
# 3. Patients with missing BMI
trial |>
  filter(is.na(bmi)) |>
  select(patient_id, arm, bmi)
```

```r
# A tibble: 3 × 3
  patient_id arm       bmi
  <chr>      <fct>   <dbl>
1 P017       Placebo    NA
2 P058       Drug A     NA
3 P103       Drug B     NA
```
{% endcapture %}
{% include question.html header="Exercise: Get to know the trial" text=text solution=solution %}

{% capture text %}
**Every page in this section starts with a "Setup for this page" card** that contains the code from Steps 1 to 3. If you open R fresh, or jump straight to a later page, run that code first.
{% endcapture %}
{% include alert.html text=text color=secondary %}
