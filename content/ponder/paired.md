---
section: Data Analysis with pondeR
nav_order: 5
title: Comparing Paired Measurements
topics: paired t-test, Wilcoxon signed-rank test, long format, pivot_longer, before and after
---

Measurements are **paired** when they come from the **same patients**: blood pressure **before and after** treatment, the left eye vs the right eye, or a patient matched to a control.

Paired data need **paired tests**. Each patient acts as their own control, so differences **between** patients (some simply have higher blood pressure than others) are removed. That makes paired tests much more powerful.

| If the **differences** (after minus before) are... | Test |
|:--|:--|
| normally distributed | **Paired t-test** |
| not normally distributed | **Wilcoxon signed-rank test** |

{% capture text %}{% include ponder_setup.md %}{% endcapture %}
{% include question.html header="Setup for this page" text=text %}

{% capture text %}
Our data are in **wide format**: one row per patient, with baseline and week-12 values in **separate columns**.

```r
drug_a <- trial |> filter(arm == "Drug A")

drug_a |>
  select(patient_id, sbp_baseline, sbp_week12) |>
  head(3)
```

```r
# A tibble: 3 × 3
  patient_id sbp_baseline sbp_week12
  <chr>             <dbl>      <dbl>
1 P041                163        142
2 P042                138        123
3 P043                165        154
```

`run_diff()` needs **long format**: one row per **measurement**, with one column saying **when** it was taken and one column holding the **value**. `pivot_longer()` from `tidyr` does this:

```r
drug_a_long <- drug_a |>
  select(patient_id, sbp_baseline, sbp_week12) |>
  pivot_longer(
    cols         = c(sbp_baseline, sbp_week12),
    names_to     = "time",
    names_prefix = "sbp_",
    values_to    = "sbp"
  ) |>
  mutate(time = factor(time, levels = c("baseline", "week12")))

head(drug_a_long)
```

```r
# A tibble: 6 × 3
  patient_id time       sbp
  <chr>      <fct>    <dbl>
1 P041       baseline   163
2 P041       week12     142
3 P042       baseline   138
4 P042       week12     123
5 P043       baseline   165
6 P043       week12     154
```

- `cols`: the columns to stack
- `names_to`: the new column that stores the old column **names** (the time point)
- `names_prefix = "sbp_"`: removes "sbp_" so the time points read `baseline` and `week12`
- `values_to`: the new column that stores the **values**

Each patient now appears **twice**, and `patient_id` tells R which two rows belong together.
{% endcapture %}
{% include question.html header="Wide and long format" text=text %}

# **Paired t-test**

{% capture text %}
**Clinical question:** Did systolic blood pressure fall after 12 weeks on Drug A?

Tell `run_diff()` that the data are paired, and which column identifies each patient:

```r
res_paired <- run_diff(
  drug_a_long,
  outcome    = "sbp",
  group      = "time",
  paired     = TRUE,
  subject_id = "patient_id"
)
res_paired
res_paired$assumptions
```

```r
=== Automatic Statistical Comparison ===

Test Used: Paired t-test
Parametric: TRUE

Test Results:
  Statistic: 14.8603
  P-value: < 0.001 ***
  Effect size: large (2.350)

Data Summary:
    Group  n   Mean        SD Median
 baseline 40 150.55  9.963909  151.0
   week12 40 136.70 12.681907  136.5

                                       Check            Result  p-value
1 Normality: differences (baseline − week12) Shapiro-Wilk test 0.108624
  Decision
1       OK
```

- pondeR checked normality on the **differences** between the two time points, not on each time point separately. The differences were normal (p = 0.11), so it used the **paired t-test**.
- Mean SBP fell from **150.6** to **136.7 mmHg**, a drop of **13.9 mmHg** (p < 0.001).
- The effect size is a **paired Cohen's d** of 2.35, which pondeR labels **large**.

⚠️ **Always give `subject_id`.** It makes pondeR line up each patient's two measurements correctly, even if the rows are shuffled. Without it, pondeR assumes the rows are already in the same patient order in both groups, and warns you.
{% endcapture %}
{% include question.html header="Did SBP fall on Drug A?" text=text %}

{% capture text %}
Base R's `t.test()` works on the **wide** data with `paired = TRUE`:

```r
t.test(drug_a$sbp_baseline, drug_a$sbp_week12, paired = TRUE)
```

```r
	Paired t-test

data:  drug_a$sbp_baseline and drug_a$sbp_week12
t = 14.86, df = 39, p-value < 2.2e-16
alternative hypothesis: true mean difference is not equal to 0
95 percent confidence interval:
 11.96482 15.73518
sample estimates:
mean difference 
          13.85 
```

Same t = 14.86. Base R also gives the **95% confidence interval** of the drop: **12.0 to 15.7 mmHg**.
{% endcapture %}
{% include question.html header="Check against base R" text=text %}

{% capture text %}
A box plot of paired data:

```r
plot_diff(
  drug_a_long,
  outcome    = "sbp",
  group      = "time",
  paired     = TRUE,
  plot_title = "Drug A: systolic BP before and after 12 weeks",
  xlab       = "Time point",
  ylab       = "Systolic BP (mmHg)"
)$plots[[1]]
```

{% include figure.html img="ponder/paired_sbp_drugA.png" alt="Box plot of systolic BP at baseline and week 12 for Drug A" width="75%" %}

A box plot hides the pairing. A **"spaghetti plot"** shows it: one line per patient. Build it with `ggplot2`, using `group = patient_id` to connect each patient's two points:

```r
ggplot(drug_a_long, aes(x = time, y = sbp, group = patient_id)) +
  geom_line(color = "grey60") +
  geom_point(color = "#2C7FB8", size = 2) +
  labs(title = "Each line is one Drug A patient",
       x = "Time point", y = "Systolic BP (mmHg)") +
  theme_classic()
```

{% include figure.html img="ponder/paired_spaghetti_drugA.png" alt="Spaghetti plot connecting each patient's baseline and week 12 systolic BP" width="75%" %}

Almost every line slopes **downward**. That consistency is why the paired test is so convincing.
{% endcapture %}
{% include question.html header="Visualizing paired data" text=text %}

# **Wilcoxon signed-rank test**

{% capture text %}
**Clinical question:** Did CRP (inflammation) fall after 12 weeks on Drug A?

Reshape CRP the same way, then run the same code:

```r
crp_long <- drug_a |>
  select(patient_id, crp_baseline, crp_week12) |>
  pivot_longer(
    cols         = c(crp_baseline, crp_week12),
    names_to     = "time",
    names_prefix = "crp_",
    values_to    = "crp"
  ) |>
  mutate(time = factor(time, levels = c("baseline", "week12")))

res_crp <- run_diff(crp_long, outcome = "crp", group = "time",
                    paired = TRUE, subject_id = "patient_id")
res_crp
res_crp$assumptions
```

```r
=== Automatic Statistical Comparison ===

Test Used: Wilcoxon signed-rank test
Parametric: FALSE

Test Results:
  Statistic: 624.0000
  P-value: < 0.001 ***
  Effect size: very large (0.684)

Data Summary:
    Group  n   Mean       SD Median
 baseline 40 3.3025 2.972738   2.85
   week12 40 2.5975 2.598568   1.80

Warnings:
  - cannot compute exact p-value with ties

                                       Check            Result      p-value
1 Normality: differences (baseline − week12) Shapiro-Wilk test 1.811632e-05
  Decision
1 VIOLATED
```

The CRP differences were **not normal** (p < 0.001), so pondeR used the **Wilcoxon signed-rank test**. Median CRP fell from **2.85** to **1.80 mg/L** (p < 0.001). The effect size is the **paired rank-biserial correlation** (0.68, very large).

The warning about **ties** is harmless: some patients had identical values, so R uses a normal approximation for the p-value instead of the exact calculation.

Base R equivalent:

```r
wilcox.test(drug_a$crp_baseline, drug_a$crp_week12, paired = TRUE)
```

```r
	Wilcoxon signed rank test with continuity correction

data:  drug_a$crp_baseline and drug_a$crp_week12
V = 624, p-value = 0.0002426
alternative hypothesis: true location shift is not equal to 0
```
{% endcapture %}
{% include question.html header="Did CRP fall on Drug A?" text=text %}

{% capture text %}
1. Did SBP change from baseline to week 12 in the **Placebo** arm? What does the answer tell you about why trials need a placebo group?
2. In the **Drug B** arm, did SBP keep falling **between week 4 and week 12**?
{% endcapture %}
{% capture solution %}
```r
# 1. Placebo: baseline vs week 12
placebo_long <- trial |>
  filter(arm == "Placebo") |>
  select(patient_id, sbp_baseline, sbp_week12) |>
  pivot_longer(cols = c(sbp_baseline, sbp_week12), names_to = "time",
               names_prefix = "sbp_", values_to = "sbp") |>
  mutate(time = factor(time, levels = c("baseline", "week12")))

run_diff(placebo_long, outcome = "sbp", group = "time",
         paired = TRUE, subject_id = "patient_id")
```

```r
=== Automatic Statistical Comparison ===

Test Used: Paired t-test
Parametric: TRUE

Test Results:
  Statistic: 2.6729
  P-value: 0.0109 *
  Effect size: small (0.423)

Data Summary:
    Group  n    Mean       SD Median
 baseline 40 150.950 10.05102    150
   week12 40 148.375 11.24024    145
```

Even on **placebo**, SBP fell by about **2.6 mmHg** (p = 0.011). Blood pressure can fall without an active drug: patients may change their lifestyle, become used to being measured, or show *regression to the mean*. This is why a drug must be compared with **placebo**, not only with its own baseline. You will make that comparison on **Three or More Groups**.

```r
# 2. Drug B: week 4 vs week 12
drug_b_long <- trial |>
  filter(arm == "Drug B") |>
  select(patient_id, sbp_week4, sbp_week12) |>
  pivot_longer(cols = c(sbp_week4, sbp_week12), names_to = "time",
               names_prefix = "sbp_", values_to = "sbp") |>
  mutate(time = factor(time, levels = c("week4", "week12")))

run_diff(drug_b_long, outcome = "sbp", group = "time",
         paired = TRUE, subject_id = "patient_id")
```

```r
=== Automatic Statistical Comparison ===

Test Used: Paired t-test
Parametric: TRUE

Test Results:
  Statistic: 3.3053
  P-value: 0.0020 **
  Effect size: medium (0.523)

Data Summary:
  Group  n   Mean       SD Median
  week4 40 143.25 11.52200  144.0
 week12 40 139.30 10.61735  139.5
```

Yes. SBP fell a further **4 mmHg** between week 4 and week 12 (p = 0.002).
{% endcapture %}
{% include question.html header="Exercise: More paired comparisons" text=text solution=solution %}

{% capture text %}
**Key Takeaways**

- Use **paired** tests when the same patients are measured twice.
- Reshape wide data to long format with `pivot_longer()`.
- `run_diff(..., paired = TRUE, subject_id = "patient_id")` chooses between the **paired t-test** and the **Wilcoxon signed-rank test** by checking normality of the **differences**.
- For more than two time points, use a **repeated measures ANOVA** (see **[Repeated Measures](repeated_measures.html)**).
{% endcapture %}
{% include alert.html text=text color=secondary %}
