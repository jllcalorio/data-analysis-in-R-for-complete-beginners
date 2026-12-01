---
section: Data Analysis with pondeR
nav_order: 6
title: Comparing Three or More Groups
topics: one-way ANOVA, Welch's ANOVA, Kruskal-Wallis, Tukey HSD, Games-Howell, Dunn's test, post hoc
---

Our trial has **three** arms. Comparing them two at a time with t-tests (Placebo vs A, Placebo vs B, A vs B) would inflate the chance of a false positive. Instead, we first run **one** overall (omnibus) test, and only if it is significant do we ask **which** groups differ with a **post hoc** test.

| If... | Overall test | Post hoc test |
|:--|:--|:--|
| residuals are normal, variances equal | **One-way ANOVA** | Tukey HSD |
| residuals are normal, variances differ | **Welch's ANOVA** | Games-Howell |
| residuals are not normal | **Kruskal-Wallis test** | Dunn's test |

`run_diff()` handles all three, **including the post hoc tests**.

{% capture text %}{% include ponder_setup.md %}{% endcapture %}
{% include question.html header="Setup for this page" text=text %}

# **One-way ANOVA**

{% capture text %}
**Clinical question:** Does the 12-week change in systolic BP differ between Placebo, Drug A, and Drug B?

This is the **main question of the trial**.

```r
res_anova <- run_diff(trial, outcome = "sbp_change", group = "arm")
res_anova
```

```r
=== Automatic Statistical Comparison ===

Test Used: One-way ANOVA
Parametric: TRUE

Test Results:
  Statistic: 39.3720
  P-value: < 0.001 ***
  Effect size: large (0.402)

Data Summary:
   Group  n    Mean       SD Median
 Placebo 40  -2.575 6.092818   -2.5
  Drug A 40 -13.850 5.894587  -13.0
  Drug B 40  -9.850 5.265027  -11.0


Post-Hoc Tests (Tukey HSD):
Significant comparisons:
 Group 1 Group 2 Adjusted p-value Significance
 Placebo  Drug A     9.747758e-14          ***
 Placebo  Drug B     3.479274e-07          ***
  Drug A  Drug B     6.704005e-03           **
```

**How to read it:**

- **One-way ANOVA:** the residuals were normal and the variances equal.
- **F = 39.37, p < 0.001:** the arms do **not** all have the same mean change.
- **Effect size:** eta-squared = 0.40, meaning **40%** of the variation in SBP change is explained by the treatment arm. That is a **large** effect.
- **Post hoc (Tukey HSD):** because the ANOVA was significant, pondeR compared every pair. **All three pairs differ:** both drugs beat placebo, and Drug A beat Drug B.

The **Adjusted p-value** is corrected for making three comparisons. `9.747758e-14` is scientific notation for 0.0000000000000975, which you would report as **p < 0.001**.
{% endcapture %}
{% include question.html header="Which drug lowers SBP the most?" text=text %}

{% capture text %}
The full post hoc table is in `$posthoc_result`. It has many columns, so select the ones you need:

```r
res_anova$posthoc_result[, c("Group 1", "Group 2", "Adjusted p-value",
                             "Significance", "Interpretation")]
```

```r
  Group 1 Group 2 Adjusted p-value Significance
1 Placebo  Drug A     9.747758e-14          ***
2 Placebo  Drug B     3.479274e-07          ***
3  Drug A  Drug B     6.704005e-03           **
                       Interpretation
1 Placebo has higher mean than Drug A
2 Placebo has higher mean than Drug B
3   Drug A has lower mean than Drug B
```

Remember that `sbp_change` is **negative** when blood pressure falls. "Placebo has higher mean than Drug A" therefore means Placebo patients had a **smaller drop**.
{% endcapture %}
{% include question.html header="The post hoc table" text=text %}

{% capture text %}
```r
plot_diff(
  trial,
  outcome    = "sbp_change",
  group      = "arm",
  plot_title = "Change in systolic BP after 12 weeks",
  xlab       = "Treatment arm",
  ylab       = "Week 12 minus baseline (mmHg)"
)$plots[[1]]
```

{% include figure.html img="ponder/three_groups_sbp_change.png" alt="Box plot of change in SBP by treatment arm with post hoc brackets" width="80%" %}

The **brackets** show the significant post hoc (Tukey) comparisons, and the **subtitle** names the overall test.
{% endcapture %}
{% include question.html header="Plot with post hoc brackets" text=text %}

{% capture text %}
```r
fit <- aov(sbp_change ~ arm, data = trial)
summary(fit)
TukeyHSD(fit)
```

```r
             Df Sum Sq Mean Sq F value   Pr(>F)    
arm           2   2614  1307.0   39.37 8.42e-14 ***
Residuals   117   3884    33.2                     
---
Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

  Tukey multiple comparisons of means
    95% family-wise confidence level

Fit: aov(formula = sbp_change ~ arm, data = trial)

$arm
                  diff         lwr       upr     p adj
Drug A-Placebo -11.275 -14.3334035 -8.216596 0.0000000
Drug B-Placebo  -7.275 -10.3334035 -4.216596 0.0000003
Drug B-Drug A    4.000   0.9415965  7.058404 0.0067040
```

Same F and the same Tukey p-values. Base R's `TukeyHSD()` also gives the **difference** between each pair with its 95% CI: Drug A lowered SBP **11.3 mmHg more** than placebo (95% CI 8.2 to 14.3).
{% endcapture %}
{% include question.html header="Check against base R: aov() and TukeyHSD()" text=text %}

# **Welch's ANOVA**

{% capture text %}
**Clinical question:** Does heart rate at week 12 differ between the arms?

On **[Checking Assumptions](assumptions.html)** you saw that heart rate is much more variable in the Drug B arm.

```r
res_welch <- run_diff(trial, outcome = "hr_week12", group = "arm")
res_welch
```

```r
=== Automatic Statistical Comparison ===

Test Used: Welch's ANOVA
Parametric: TRUE

Test Results:
  Statistic: 9.5065
  P-value: < 0.001 ***
  Effect size: large (0.180)

Data Summary:
   Group  n   Mean        SD Median
 Placebo 40 74.875  6.664823   74.5
  Drug A 40 74.700  5.862528   74.5
  Drug B 40 67.200 10.021004   67.5


Post-Hoc Tests (Games-Howell):
Significant comparisons:
 Group 1 Group 2 Adjusted p-value Significance
 Placebo  Drug B     0.0004126552          ***
  Drug A  Drug B     0.0003685939          ***
```

Unequal variances led pondeR to **Welch's ANOVA**, followed by the **Games-Howell** post hoc test (which also does not assume equal variances). Only **Drug B** lowers heart rate. Placebo and Drug A are almost identical (74.9 vs 74.7 bpm):

```r
res_welch$posthoc_result[, c("Group 1", "Group 2", "Adjusted p-value",
                             "Significance", "Interpretation")]
```

```r
  Group 1 Group 2 Adjusted p-value Significance
1 Placebo  Drug A     0.9914658991           ns
2 Placebo  Drug B     0.0004126552          ***
3  Drug A  Drug B     0.0003685939          ***
                            Interpretation
1 No significant difference between groups
2      Placebo has higher mean than Drug B
3       Drug A has higher mean than Drug B
```

Base R equivalent of Welch's ANOVA:

```r
oneway.test(hr_week12 ~ arm, data = trial, var.equal = FALSE)
```

```r
	One-way analysis of means (not assuming equal variances)

data:  hr_week12 and arm
F = 9.5065, num df = 2.000, denom df = 75.187, p-value = 0.0002086
```

```r
plot_diff(trial, outcome = "hr_week12", group = "arm",
          plot_title = "Heart rate at week 12",
          xlab = "Treatment arm", ylab = "Heart rate (bpm)")$plots[[1]]
```

{% include figure.html img="ponder/three_groups_hr.png" alt="Box plot of heart rate at week 12 by treatment arm" width="80%" %}
{% endcapture %}
{% include question.html header="Does heart rate differ between arms?" text=text %}

# **Kruskal-Wallis test**

{% capture text %}
**Clinical question:** Does CRP at week 12 differ between the arms?

```r
res_kw <- run_diff(trial, outcome = "crp_week12", group = "arm")
res_kw
res_kw$assumptions
```

```r
=== Automatic Statistical Comparison ===

Test Used: Kruskal-Wallis test
Parametric: FALSE

Test Results:
  Statistic: 4.1776
  P-value: 0.1238
  Effect size: small (0.035)

Data Summary:
   Group  n   Mean       SD Median
 Placebo 40 3.0950 1.908275   2.65
  Drug A 40 2.5975 2.598568   1.80
  Drug B 40 2.6175 2.143671   1.90

                    Check                Result      p-value Decision
1    Normality: residuals Lilliefors (K-S) test 1.457729e-09 VIOLATED
2 Homogeneity of variance         Levene's test 6.936178e-01       OK
```

CRP is skewed, so pondeR used the non-parametric **Kruskal-Wallis test**. The medians look different (2.65 vs 1.80 vs 1.90 mg/L), but the test is **not significant** (p = 0.12). Because the overall test is not significant, **no post hoc test is run**: there is nothing to follow up.

💡 On **Paired Measurements**, CRP **did** fall significantly **within** the Drug A arm. Here, the arms do not differ significantly **from each other** at week 12. These are different questions, and both answers are correct.

Base R equivalent:

```r
kruskal.test(crp_week12 ~ arm, data = trial)
```

```r
	Kruskal-Wallis rank sum test

data:  crp_week12 by arm
Kruskal-Wallis chi-squared = 4.1776, df = 2, p-value = 0.1238
```

When Kruskal-Wallis **is** significant, pondeR follows it with **Dunn's test** automatically.
{% endcapture %}
{% include question.html header="Does CRP differ between arms?" text=text %}

# **Many outcomes at once**

{% capture text %}
Give `outcome` a **vector** of columns, and add `summary_table = TRUE`. pondeR picks the right test **for each outcome** and collects everything in one table:

```r
res_multi <- run_diff(
  trial,
  outcome       = c("sbp_change", "hr_week12", "crp_week12"),
  group         = "arm",
  summary_table = TRUE
)

as_gt(res_multi$summary_table)
```

{% include figure.html img="ponder/three_groups_summary_table.png" alt="Summary table of three outcomes compared across treatment arms" width="100%" %}

- The superscript letters show the test used for each outcome (ᵃ one-way ANOVA, ᵇ Welch's ANOVA, ᶜ Kruskal-Wallis).
- **ES (95% CI)** is the effect size with its confidence interval.
- **Adjusted p-value** corrects for testing **three outcomes** (Benjamini-Hochberg method by default).
- **Interpretation** summarises the post hoc results in words.

To draw every plot at once, pass the result to `plot_diff()`:

```r
all_plots <- plot_diff(res_multi)
all_plots$plots$sbp_change
all_plots$plots$hr_week12
```
{% endcapture %}
{% include question.html header="One table for several outcomes" text=text %}

{% capture text %}
| Situation | pondeR | Base R |
|:--|:--|:--|
| One-way ANOVA + Tukey | `run_diff(data, outcome, group)` | `aov()` + `TukeyHSD()` |
| Welch's ANOVA + Games-Howell | `run_diff(data, outcome, group)` | `oneway.test(var.equal = FALSE)` + `rstatix::games_howell_test()` |
| Kruskal-Wallis + Dunn | `run_diff(data, outcome, group)` | `kruskal.test()` + `rstatix::dunn_test()` |
| Many outcomes | `run_diff(..., outcome = c(...), summary_table = TRUE)` | a loop or `lapply()` |
{% endcapture %}
{% include question.html header="Summary: one function, three tests plus post hoc" text=text %}

{% capture text %}
1. **Randomization check:** do the three arms differ in **age**?
2. Compare **SBP at week 12** (`sbp_week12`, not the change) across the arms. Which pairs differ? Why is the Drug A vs Drug B comparison significant for `sbp_change` but not for `sbp_week12`?
{% endcapture %}
{% capture solution %}
```r
# 1. Age by arm
run_diff(trial, outcome = "age", group = "arm")
```

```r
=== Automatic Statistical Comparison ===

Test Used: One-way ANOVA
Parametric: TRUE

Test Results:
  Statistic: 0.1187
  P-value: 0.8882
  Effect size: very small (0.002)

Data Summary:
   Group  n   Mean       SD Median
 Placebo 40 54.775 9.219510   54.0
  Drug A 40 55.500 9.232051   55.5
  Drug B 40 55.700 8.318037   56.5
```

No difference (p = 0.89). Randomization produced arms of similar age.

```r
# 2. SBP at week 12
res_wk12 <- run_diff(trial, outcome = "sbp_week12", group = "arm")
res_wk12
```

```r
=== Automatic Statistical Comparison ===

Test Used: One-way ANOVA
Parametric: TRUE

Test Results:
  Statistic: 11.2738
  P-value: < 0.001 ***
  Effect size: large (0.162)

Data Summary:
   Group  n    Mean       SD Median
 Placebo 40 148.375 11.24024  145.0
  Drug A 40 136.700 12.68191  136.5
  Drug B 40 139.300 10.61735  139.5


Post-Hoc Tests (Tukey HSD):
Significant comparisons:
 Group 1 Group 2 Adjusted p-value Significance
 Placebo  Drug A     4.368857e-05          ***
 Placebo  Drug B     1.800106e-03           **
```

Both drugs differ from placebo, but **Drug A vs Drug B is not significant** at week 12. The SDs of `sbp_week12` (about 11 to 13 mmHg) are about **twice** those of `sbp_change` (about 5 to 6 mmHg), because week-12 values still contain all the differences between patients that existed at baseline. Analysing the **change** removes those differences, which makes smaller effects easier to detect. (The page **[Linear Regression](linear_regression.html)** shows an even better approach: adjusting for baseline.)
{% endcapture %}
{% include question.html header="Exercise: Compare the arms" text=text solution=solution %}

{% capture text %}
**Key Takeaways**

- For 3 or more groups, run **one overall test** first, then **post hoc** tests if it is significant.
- `run_diff()` chooses between **one-way ANOVA**, **Welch's ANOVA**, and **Kruskal-Wallis**, and runs the matching post hoc test (**Tukey**, **Games-Howell**, or **Dunn**).
- Report the **effect size** (eta-squared or epsilon-squared) and the **adjusted** p-values.
- `summary_table = TRUE` analyses many outcomes at once and adjusts for multiple testing.
{% endcapture %}
{% include alert.html text=text color=secondary %}
