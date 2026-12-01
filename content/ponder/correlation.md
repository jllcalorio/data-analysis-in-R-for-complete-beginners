---
section: Data Analysis with pondeR
nav_order: 9
title: Correlation
topics: correlation, Pearson, Spearman, Kendall, scatter plot, heatmap, run_correl, plot_heatmap
---

**Correlation** measures how strongly two numeric variables move **together**. The correlation coefficient ranges from **-1** to **+1**:

| Value | Meaning |
|:--|:--|
| **+1** | perfect positive: as one goes up, the other goes up |
| **0** | no linear relationship |
| **-1** | perfect negative: as one goes up, the other goes down |

| Method | Use when |
|:--|:--|
| **Pearson's r** | both variables are numeric and normally distributed |
| **Spearman's rho** | data are skewed or ranked (ordinal) |
| **Kendall's tau** | like Spearman, but better for small samples or many tied values |

`run_correl()` checks each pair of variables and **chooses the method for you**.

{% capture text %}{% include ponder_setup.md %}{% endcapture %}
{% include question.html header="Setup for this page" text=text %}

{% capture text %}
**Clinical question:** Is BMI related to baseline systolic BP?

Always plot the relationship **before** calculating a number:

```r
ggplot(trial, aes(x = bmi, y = sbp_baseline)) +
  geom_point(color = "#2C7FB8", alpha = 0.7) +
  geom_smooth(method = "lm", color = "black") +
  labs(title = "Baseline SBP rises with BMI",
       x = "BMI (kg/m²)", y = "Baseline systolic BP (mmHg)") +
  theme_classic()
```

{% include figure.html img="ponder/corr_scatter_bmi_sbp.png" alt="Scatter plot of baseline SBP against BMI with a fitted line" width="75%" %}

The points drift **upward** from left to right, with a lot of scatter: a **positive, moderate** relationship. (R also warns that it removed 3 rows: those are the patients with missing BMI.)
{% endcapture %}
{% include question.html header="Look first: a scatter plot" text=text %}

{% capture text %}
Give `run_correl()` a data frame with the two columns. `summary_table_only = TRUE` returns one tidy table that includes the confidence interval and p-value:

```r
run_correl(trial[c("bmi", "sbp_baseline")], summary_table_only = TRUE)
```

```r
  Variable 1   Variable 2 Correlation 95% CI lower 95% CI upper   p-value
1        bmi sbp_baseline   0.4144883    0.2519098    0.5543129 3.385e-06
   Method   n
1 Pearson 117
```

- Both variables were normal, so pondeR used **Pearson's r**.
- **r = 0.41** (95% CI 0.25 to 0.55), **p < 0.001**: a significant positive correlation.
- **n = 117**: the 3 patients with missing BMI were left out automatically.

Base R equivalent:

```r
cor.test(trial$bmi, trial$sbp_baseline)
```

```r
	Pearson's product-moment correlation

data:  trial$bmi and trial$sbp_baseline
t = 4.8842, df = 115, p-value = 3.385e-06
alternative hypothesis: true correlation is not equal to 0
95 percent confidence interval:
 0.2519098 0.5543129
sample estimates:
      cor 
0.4144883 
```
{% endcapture %}
{% include question.html header="One pair of variables" text=text %}

{% capture text %}
Give `run_correl()` **several** columns, and it correlates **every pair**. Add `interpretation = "medicine"` for a plain-language strength label:

```r
clinical_vars <- trial |>
  select(age, bmi, sbp_baseline, hr_week12, crp_baseline)

corr_table <- run_correl(clinical_vars,
                         summary_table_only = TRUE,
                         interpretation     = "medicine")

corr_table[, c("Variable 1", "Variable 2", "Correlation", "Method",
               "Adjusted p-value", "Interpretation")]
```

```r
     Variable 1   Variable 2  Correlation  Method Adjusted p-value
1           age          bmi -0.101526772 Pearson         0.460105
2           age sbp_baseline  0.307562283 Pearson         0.003164
3           age    hr_week12 -0.006815052 Kendall         0.952866
4           age crp_baseline -0.062385379 Kendall         0.462949
5           bmi sbp_baseline  0.414488272 Pearson        3.385e-05
6           bmi    hr_week12 -0.074360401 Kendall         0.460105
7           bmi crp_baseline  0.195990364 Kendall         0.006507
8  sbp_baseline    hr_week12 -0.003761044 Kendall         0.952866
9  sbp_baseline crp_baseline -0.037858274 Kendall         0.685858
10    hr_week12 crp_baseline -0.073767979 Kendall         0.460105
   Interpretation
1            Poor
2            Fair
3            None
4            None
5            Fair
6            None
7            Poor
8            None
9            None
10           None
```

**What happened:**

- pondeR used **Pearson** for pairs where both variables are normal, and **Kendall's tau** for pairs involving **CRP** (skewed) or **heart rate** (not normal, with many tied whole-number values).
- With 10 pairs tested, the **Adjusted p-value** corrects for multiple testing.
- Three correlations are significant after adjustment: **age-SBP** (r = 0.31), **BMI-SBP** (r = 0.41), and **BMI-CRP** (tau = 0.20).
- The **medicine** labels (Poor, Fair, Moderate, Very strong) use thresholds common in clinical research. Other options are `"psychology"` and `"politics"`.

💡 Use `method = "spearman"` (or `"pearson"`, `"kendall"`) to force one method for every pair.
{% endcapture %}
{% include question.html header="A correlation matrix" text=text %}

{% capture text %}
To correlate a few variables **against one outcome only**, use `y` and `z`:

```r
run_correl(clinical_vars, y = c("age", "bmi"), z = "sbp_baseline",
           summary_table_only = TRUE)
```

```r
  Variable 1   Variable 2 Correlation 95% CI lower 95% CI upper   p-value
1        age sbp_baseline   0.3075623    0.1358077    0.4613693 0.0006329
2        bmi sbp_baseline   0.4144883    0.2519098    0.5543129 3.385e-06
   Method   n Adjusted p-value
1 Pearson 120        0.0006329
2 Pearson 117        6.769e-06
```
{% endcapture %}
{% include question.html header="Correlate against one outcome" text=text %}

{% capture text %}
`plot_heatmap()` runs the correlations and draws them in one step. `show_coef = TRUE` writes the coefficients in the cells:

```r
plot_heatmap(clinical_vars, show_coef = TRUE,
             plot_title = "Correlations among clinical variables")
```

{% include figure.html img="ponder/corr_heatmap_ponder.png" alt="Heatmap of correlations among age, BMI, SBP, heart rate and CRP" width="80%" %}

- **Red** = positive, **blue** = negative, **white** = near zero.
- A grey **×** marks correlations that are **not significant**.
{% endcapture %}
{% include question.html header="Visualize with plot_heatmap()" text=text %}

{% capture text %}
- **Correlation is not causation.** BMI and SBP are correlated, but this alone does not prove that BMI **causes** high blood pressure.
- **Correlation only measures straight-line (or monotonic) relationships.** A U-shaped relationship can have r = 0. This is why you **plot first**.
- **Outliers** can create or hide a correlation. Look for them in the scatter plot.
- To **predict** one variable from others, or to account for several variables at once, use **regression** (next page: **[Linear Regression](linear_regression.html)**).
{% endcapture %}
{% include question.html header="Cautions when interpreting correlations" text=text %}

{% capture text %}
1. Is **age** correlated with **baseline SBP**? Which method did pondeR use, and how strong is the correlation?
2. How strongly is **CRP at baseline** correlated with **CRP at week 12**? Why did pondeR not use Pearson's r?
{% endcapture %}
{% capture solution %}
```r
# 1. Age and baseline SBP
run_correl(trial[c("age", "sbp_baseline")], summary_table_only = TRUE)
```

```r
  Variable 1   Variable 2 Correlation 95% CI lower 95% CI upper   p-value
1        age sbp_baseline   0.3075623    0.1358077    0.4613693 0.0006329
   Method   n
1 Pearson 120
```

**Pearson's r = 0.31** (95% CI 0.14 to 0.46, p < 0.001): older patients tend to have higher SBP. The correlation is positive but **weak to fair**.

```r
# 2. CRP at baseline and week 12
run_correl(trial[c("crp_baseline", "crp_week12")], summary_table_only = TRUE)
```

```r
    Variable 1 Variable 2 Correlation 95% CI lower 95% CI upper   p-value
1 crp_baseline crp_week12   0.7430249    0.6841639    0.7922692 < 2.2e-16
   Method   n
1 Kendall 120
```

**Kendall's tau = 0.74** (p < 0.001): a **strong** correlation. Patients with high CRP at baseline still had high CRP at week 12. pondeR used Kendall's tau because CRP is **skewed** and has many tied values (it is recorded to one decimal place).
{% endcapture %}
{% include question.html header="Exercise: Correlations" text=text solution=solution %}

{% capture text %}
**Key Takeaways**

- **Plot first**, then calculate.
- `run_correl()` chooses **Pearson**, **Spearman**, or **Kendall** for each pair and adjusts p-values for multiple testing.
- Use `summary_table_only = TRUE` for one tidy table and `interpretation = "medicine"` for strength labels.
- `plot_heatmap()` visualizes a whole correlation matrix.
- Correlation is **not** causation.
{% endcapture %}
{% include alert.html text=text color=secondary %}
