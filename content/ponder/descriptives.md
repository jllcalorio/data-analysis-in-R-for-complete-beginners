---
section: Data Analysis with pondeR
nav_order: 2
title: Descriptive Statistics (Table 1)
topics: descriptive statistics, Table 1, run_summarytable, mean, SD, median, IQR
---

Almost every clinical research paper begins with **Table 1**: a summary of who the participants were. In a trial, it shows that the treatment arms were similar **before** treatment started.

With base R and `dplyr`, building Table 1 takes many lines of `group_by()` and `summarise()`. With pondeR, it takes **one function**: `run_summarytable()`.

{% capture text %}{% include ponder_setup.md %}{% endcapture %}
{% include question.html header="Setup for this page" text=text %}

{% capture text %}
Give `run_summarytable()` your data and the columns you want to summarise:

```r
run_summarytable(
  trial,
  summarize_what = c("age", "sex", "smoker", "bmi", "sbp_baseline", "crp_baseline")
)
```

In RStudio, the table appears in the **Viewer** pane:

{% include figure.html img="ponder/table_overall.png" alt="Summary table of all 120 patients" width="60%" %}

pondeR chose the right summary for each type of variable:

- **numeric** variables (age, BMI, SBP, CRP): **mean ± SD**
- **categorical** variables (sex, smoker): **n (%)**
- **missing values** are counted in their own row (3 patients without BMI)

For yes/no variables such as `smoker`, only the **Yes** row is shown, because the No row is simply the rest.
{% endcapture %}
{% include question.html header="Your first summary table" text=text %}

{% capture text %}
Add `split_by` to summarise **each treatment arm separately**, and make the table report-ready with clear labels and a title:

```r
table1 <- run_summarytable(
  trial,
  summarize_what   = c("age", "sex", "smoker", "bmi", "sbp_baseline", "crp_baseline"),
  split_by         = "arm",
  split_by_header  = "Treatment arm",
  rename_variables = list(
    age          ~ "Age (years)",
    sex          ~ "Sex",
    smoker       ~ "Current smoker",
    bmi          ~ "BMI (kg/m²)",
    sbp_baseline ~ "Systolic BP (mmHg)",
    crp_baseline ~ "CRP (mg/L)"
  ),
  table_name = "Table 1. Baseline characteristics by treatment arm"
)

table1
```

{% include figure.html img="ponder/table1_by_arm.png" alt="Table 1 of baseline characteristics by treatment arm" width="75%" %}

The three arms look **very similar** before treatment, which is exactly what randomization is supposed to achieve.

💡 `rename_variables` uses the **formula** notation `old_name ~ "New label"`. The `~` (tilde) is read as *"becomes"*.
{% endcapture %}
{% include question.html header="Table 1: Baseline characteristics by arm" text=text %}

{% capture text %}
Look at CRP in the table above: Placebo has **2.92 ± 1.94**. A standard deviation that is two-thirds of the mean is a warning sign that the data are **skewed** (a few patients have very high values).

For skewed variables, report the **median (IQR)** instead:

```r
run_summarytable(
  trial,
  summarize_what        = c("crp_baseline", "crp_week12"),
  split_by              = "arm",
  continuous_statistics = "medianIQR",
  rename_variables      = list(
    crp_baseline ~ "CRP at baseline (mg/L)",
    crp_week12   ~ "CRP at week 12 (mg/L)"
  ),
  table_name = "CRP by treatment arm, median (IQR)"
)
```

{% include figure.html img="ponder/table_crp_median.png" alt="CRP by treatment arm shown as median and interquartile range" width="70%" %}

You will learn how to **check** whether a variable is skewed on the page **[Checking Assumptions](assumptions.html)**.
{% endcapture %}
{% include question.html header="Mean ± SD or median (IQR)?" text=text %}

{% capture text %}
Add `add_inferential_pvalues = TRUE`, and pondeR runs a statistical test for every row. It **chooses the test for you** by checking the assumptions first, then lists the test it used in the footnote.

Here we compare the **outcomes at week 12**:

```r
table2 <- run_summarytable(
  trial,
  summarize_what  = c("sbp_change", "hr_week12", "crp_week12",
                      "dizziness", "dry_cough", "controlled_week12"),
  split_by        = "arm",
  split_by_header = "Treatment arm",
  rename_variables = list(
    sbp_change        ~ "Change in SBP, week 12 minus baseline (mmHg)",
    hr_week12         ~ "Heart rate at week 12 (bpm)",
    crp_week12        ~ "CRP at week 12 (mg/L)",
    dizziness         ~ "Dizziness",
    dry_cough         ~ "Dry cough",
    controlled_week12 ~ "BP controlled at week 12 (< 140 mmHg)"
  ),
  add_inferential_pvalues = TRUE,
  table_name = "Table 2. Outcomes at week 12 by treatment arm"
)

table2
```

{% include figure.html img="ponder/table2_outcomes.png" alt="Table 2 of outcomes at week 12 with p-values and post hoc footnotes" width="100%" %}

**How to read it:**

- The **letters** next to each p-value (ᵃ to ᵉ) tell you which test was used. This one table already uses **five different tests**: one-way ANOVA, Welch's ANOVA, Kruskal-Wallis, chi-square, and Fisher's exact test. You will learn each one in the coming pages.
- **Bold** p-values are significant (below 0.05).
- The **numbered superscripts** (², ³, ⁴...) mark which groups differ, and the footnote explains each one. For example, the change in SBP differs between **every** pair of arms.
{% endcapture %}
{% include question.html header="Adding p-values to the table" text=text %}

{% capture text %}
In a **randomized trial**, any difference between the arms at baseline is due to chance, by design. For that reason, many journals (and the CONSORT guidelines for reporting trials) recommend **not** putting p-values in the baseline Table 1. Use p-values for **outcomes** (like Table 2 above) and for **observational studies** where the groups were not randomized.
{% endcapture %}
{% include question.html header="Should Table 1 have p-values?" text=text %}

{% capture text %}
Create a table comparing **women and men** for `age`, `smoker`, `bmi`, and `sbp_baseline`, with p-values and readable labels.

Which characteristics differ significantly between the sexes?
{% endcapture %}
{% capture solution %}
```r
run_summarytable(
  trial,
  summarize_what   = c("age", "smoker", "bmi", "sbp_baseline"),
  split_by         = "sex",
  rename_variables = list(
    age          ~ "Age (years)",
    smoker       ~ "Current smoker",
    bmi          ~ "BMI (kg/m²)",
    sbp_baseline ~ "Systolic BP (mmHg)"
  ),
  add_inferential_pvalues = TRUE
)
```

{% include figure.html img="ponder/table_ex_by_sex.png" alt="Summary table comparing women and men" width="70%" %}

Two characteristics differ: men have a higher mean **BMI** (p = .006) and a higher mean **baseline systolic BP** (p = .003). Age and smoking are similar. You will run the SBP comparison as a t-test on the page **[Comparing Two Independent Groups](two_groups.html)**.

Notice that without `split_by_header` and `table_name`, pondeR writes its own title and header from the column name (`sex`).
{% endcapture %}
{% include question.html header="Exercise: Compare women and men" text=text solution=solution %}

{% capture text %}
**Key Takeaways**

- `run_summarytable()` builds a publication-ready **Table 1** in one call.
- Use `split_by` to compare groups, `rename_variables` for readable labels, and `table_name` for a title.
- Use `continuous_statistics = "medianIQR"` for **skewed** variables.
- `add_inferential_pvalues = TRUE` chooses and runs the right test for every row.
{% endcapture %}
{% include alert.html text=text color=secondary %}
