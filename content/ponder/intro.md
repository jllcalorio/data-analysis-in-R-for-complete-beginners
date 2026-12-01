---
section_id: Data Analysis with pondeR
nav_order: 5
title: Data Analysis with pondeR
topics: pondeR, statistics, automatic test selection
---

# **From one test at a time to one function at a time**

In **[Data Analysis with R](../data%20analysis/intro.html)**, you ran statistical tests one by one with `t.test()`, `aov()`, `chisq.test()`, `cor()`, `lm()`, and `glm()`. Each one worked, but for every test **you** had to:

1. check the assumptions (normality, equal variances, expected counts),
2. choose the right test based on those checks,
3. calculate an effect size,
4. run post hoc comparisons when there are more than two groups, and
5. turn the output into a table or figure you can put in a report.

**pondeR** does all five in a single function call, and it **shows its work** so you can check every decision it made.

{% capture text %}
**pondeR** is an R package written by the instructor of this workshop. Its name comes from *ponder* (to think carefully), and its tagline is *"Making Statistical Analysis a Little Bit Easier."*

pondeR functions follow three simple patterns:

| Pattern | What it does | Examples |
|:--|:--|:--|
| `run_*()` | Runs an analysis | `run_summarytable()`, `run_diff()`, `run_assoc()`, `run_correl()`, `run_logreg()` |
| `plot_*()` | Draws a publication-ready figure | `plot_diff()`, `plot_bar()`, `plot_heatmap()`, `plot_oddsratio()` |
| `save_*()` | Exports your results | `save_excel()`, `save_plots()` |

Every `plot_*()` function returns a regular `ggplot2` object, so everything you learned in **[Data Visualization](../data%20analysis/visualization.html)** still applies.
{% endcapture %}
{% include question.html header="What is pondeR?" text=text %}

{% capture text %}
Install pondeR **once per computer**. It uses many other packages, so the first installation can take several minutes. Please do this **before** the workshop day.

```r
# Install the installer (only once)
install.packages("pak")

# Install pondeR from GitHub (only once)
pak::pak("jllcalorio/pondeR")
```

Once pondeR is available on CRAN, you can also install it the usual way with `install.packages("pondeR")`.

Then **load** it at the start of every R session, together with the tidyverse packages you already know:

```r
library(pondeR)
library(dplyr)
library(tidyr)
library(readr)
library(ggplot2)
```

If a pondeR function needs an extra package that you do not have yet, it will tell you which one to install.
{% endcapture %}
{% include question.html header="Installing and loading pondeR" text=text %}

# **Same answer, more information**

{% capture text %}
On the **[Statistical Analysis](../data%20analysis/statistical_analysis.html)** page, you compared blood pressure across the three diagnosis groups in `sample_patients.csv` with `aov()` and got **F = 1.8568, p = 0.1617**.

Here is the same comparison with pondeR:

```r
library(pondeR)
library(readr)

df <- read_csv("sample_patients.csv")

res <- run_diff(df, outcome = "Blood_Pressure", group = "Diagnosis")
res
```

```r
=== Automatic Statistical Comparison ===

Test Used: One-way ANOVA
Parametric: TRUE

Test Results:
  Statistic: 1.8568
  P-value: 0.1617
  Effect size: small (0.037)

Data Summary:
        Group  n     Mean       SD Median
     Diabetes 36 139.4722 23.73362  138.5
      Healthy 23 133.8696 25.83920  127.0
 Hypertension 41 145.0976 19.77221  146.0
```

**Same F and the same p-value.** But pondeR also:

- **checked the assumptions first** and chose one-way ANOVA because they were met,
- reported an **effect size** (eta-squared = 0.037, a small effect), and
- would have run **Tukey post hoc tests** automatically if the result had been significant.

You can see exactly which checks it ran:

```r
res$assumptions
```

```r
                    Check                Result   p-value Decision
1    Normality: residuals Lilliefors (K-S) test 0.2741390       OK
2 Homogeneity of variance         Levene's test 0.1349404       OK
```
{% endcapture %}
{% include question.html header="Remember this ANOVA?" text=text %}

{% capture text %}
Automatic does **not** mean blind. pondeR follows the same decision rules a statistician would, and it:

- shows every assumption check in `$assumptions`,
- names the test it used (`Test Used:`), and
- lets you override its choice with `test_type = "parametric"` or `test_type = "nonparametric"`.

You are still the analyst. pondeR cannot know **how your data were collected**, so you must still tell it:

- whether the groups are **independent** or **paired** (the same patients measured twice),
- which variable is the **outcome** and which is the **group**, and
- whether a result is **clinically** meaningful, not just statistically significant.

The page **[Checking Assumptions](assumptions.html)** explains the decision rules in detail.
{% endcapture %}
{% include question.html header="Can I trust automatic test selection?" text=text %}

# **Our dataset for this section**

{% capture text %}
Throughout this section, we will analyse **one dataset** from start to finish, just as you would in a real study: `hypertension_trial.csv`.

It describes a **12-week randomized trial** of two blood-pressure drugs against placebo in **120 adults with hypertension** (40 per arm):

- **Placebo**, **Drug A**, and **Drug B**
- systolic blood pressure (SBP) at **baseline, week 4, and week 12**
- heart rate and C-reactive protein (CRP, an inflammation marker)
- side effects (**dizziness** and **dry cough**)
- age, sex, BMI, and smoking status

⚠️ **The data are simulated for teaching.** The drugs and patients are not real. The data were generated so that every test in this section has something to find. You can see exactly how in [data/make_hypertension_trial.R](https://github.com/jllcalorio/data-analysis-in-R-for-complete-beginners/blob/main/data/make_hypertension_trial.R).
{% endcapture %}
{% include question.html header="A simulated hypertension trial" text=text %}

{% capture text %}
| Page | Clinical question | Test(s) | pondeR function |
|:--|:--|:--|:--|
| [Getting Ready](setup.html) | What is in the data? | (data checks) | `has_na()`, `select_numvars()` |
| [Descriptive Statistics](descriptives.html) | What do the patients look like? | Table 1 | `run_summarytable()` |
| [Checking Assumptions](assumptions.html) | Which test should I use? | Shapiro-Wilk, Lilliefors, Levene | `run_diff()$assumptions` |
| [Two Independent Groups](two_groups.html) | Do men and women differ in SBP? | Student's t, Welch's t, Mann-Whitney U | `run_diff()`, `plot_diff()` |
| [Paired Measurements](paired.html) | Did SBP fall after 12 weeks? | Paired t, Wilcoxon signed-rank | `run_diff(paired = TRUE)` |
| [Three or More Groups](three_groups.html) | Which drug lowers SBP most? | One-way ANOVA, Welch's ANOVA, Kruskal-Wallis | `run_diff()`, `plot_diff()` |
| [Repeated Measures](repeated_measures.html) | How does SBP change over time? | RM ANOVA, mixed ANOVA, Friedman | `run_diff(within = )` |
| [Categorical Associations](categorical.html) | Are side effects linked to the drug? | Chi-square, Fisher's exact, McNemar | `run_assoc()`, `plot_bar()` |
| [Correlation](correlation.html) | Is BMI related to SBP? | Pearson, Spearman, Kendall | `run_correl()`, `plot_heatmap()` |
| [Linear Regression](linear_regression.html) | What predicts baseline SBP? | Simple and multiple linear regression | `lm()` |
| [Logistic Regression](logistic_regression.html) | What predicts BP control? | Logistic regression, odds ratios | `run_logreg()`, `plot_oddsratio()` |
| [Exporting Results](exporting.html) | How do I share my results? | (export) | `save_excel()`, `save_plots()` |
{% endcapture %}
{% include question.html header="Roadmap of this section" text=text %}

{% capture text %}
**Coming in a future edition:** pondeR also includes tools for metabolomics and metagenomics data (fold change, volcano plots, PCA, PLS-DA, LEfSe, and more). Those are advanced topics and are not covered in this beginner workshop.
{% endcapture %}
{% include alert.html text=text color=secondary %}
