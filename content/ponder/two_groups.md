---
section: Data Analysis with pondeR
nav_order: 4
title: Comparing Two Independent Groups
topics: independent t-test, Student's t-test, Welch's t-test, Mann-Whitney U, Cohen's d, run_diff, plot_diff
---

Two groups are **independent** when each patient belongs to only one group: women vs men, smokers vs non-smokers, Placebo vs Drug B.

| If... | Test |
|:--|:--|
| both groups are normal and have similar variances | **Student's t-test** |
| both groups are normal but the variances differ | **Welch's t-test** |
| at least one group is not normal | **Mann-Whitney U test** (also called the Wilcoxon rank-sum test) |

With pondeR, you use **the same function for all three**: `run_diff()`. It checks the assumptions and picks the test.

{% capture text %}{% include ponder_setup.md %}{% endcapture %}
{% include question.html header="Setup for this page" text=text %}

# **Student's t-test**

{% capture text %}
**Clinical question:** Is baseline systolic blood pressure different between women and men?

```r
res_sex <- run_diff(trial, outcome = "sbp_baseline", group = "sex")
res_sex
```

```r
=== Automatic Statistical Comparison ===

Test Used: Student's t-test
Parametric: TRUE

Test Results:
  Statistic: -3.0833
  P-value: 0.0025 **
  Effect size: medium (-0.563)

Data Summary:
  Group  n     Mean        SD Median
 Female 58 147.4138  9.117237    147
   Male 62 152.8387 10.088451    154
```

**How to read it:**

- **Test Used:** both groups were normal with similar variances, so pondeR chose **Student's t-test**.
- **P-value = 0.0025:** below 0.05, so the difference is **statistically significant**.
- **Effect size:** **Cohen's d = -0.56**, a **medium** effect. The minus sign only means that the first group (Female) has the lower mean.
- **Data Summary:** men average **152.8 mmHg** and women **147.4 mmHg**, a difference of about **5.4 mmHg**.

💡 **Why effect sizes matter:** a p-value tells you whether a difference is likely to be real. An effect size tells you whether it is **big**. With thousands of patients, even a 0.5 mmHg difference can be "significant" but clinically meaningless.
{% endcapture %}
{% include question.html header="Do women and men differ in baseline SBP?" text=text %}

{% capture text %}
`summary()` shows **everything**: descriptive statistics, every assumption check, the full test output with the **95% confidence interval**, and the effect size.

```r
summary(res_sex)
```

```r
=== Detailed Statistical Comparison Summary ===

Outcome Variable:  sbp_baseline
Grouping Variable: sex
Paired Analysis:   FALSE
Test Strategy:     auto (alpha = 0.05)
Test Selected:     Student's t-test

--- Descriptive Statistics ---
  Group  n     Mean        SD       SE Median     Q1     Q3 Min Max
 Female 58 147.4138  9.117237 1.197152    147 140.50 152.75 124 168
   Male 62 152.8387 10.088451 1.281235    154 145.25 160.75 130 172

--- Assumption Checks ---
                   Check                Result   p-value Decision
       Normality: Female Lilliefors (K-S) test 0.5080129       OK
         Normality: Male Lilliefors (K-S) test 0.2488272       OK
 Homogeneity of variance         Levene's test 0.2318306       OK

--- Statistical Test Results ---

	Two Sample t-test

data:  y[grp == groups[1]] and y[grp == groups[2]]
t = -3.0833, df = 118, p-value = 0.002549
alternative hypothesis: true difference in means is not equal to 0
95 percent confidence interval:
 -8.909104 -1.940730
sample estimates:
mean of x mean of y 
 147.4138  152.8387 


--- Effect Size ---
Metric:    Cohen's d
Estimate:  -0.563 [95% CI: -0.927, -0.197]
Magnitude: medium

--- Interpretation ---
Result: SIGNIFICANT difference detected (p < 0.05).
Effect size is medium (Cohen's d = -0.563).
```

**Writing it up:** *"Baseline systolic BP was higher in men than in women (mean 152.8 vs 147.4 mmHg; mean difference 5.4 mmHg, 95% CI 1.9 to 8.9; Student's t-test, t(118) = 3.08, p = 0.003; Cohen's d = 0.56)."*
{% endcapture %}
{% include question.html header="The full report with summary()" text=text %}

{% capture text %}
pondeR is not doing anything magical. You can reproduce the test with base R's `t.test()`. Setting `var.equal = TRUE` gives Student's t-test:

```r
t.test(sbp_baseline ~ sex, data = trial, var.equal = TRUE)
```

```r
	Two Sample t-test

data:  sbp_baseline by sex
t = -3.0833, df = 118, p-value = 0.002549
alternative hypothesis: true difference in means between group Female and group Male is not equal to 0
95 percent confidence interval:
 -8.909104 -1.940730
sample estimates:
mean in group Female   mean in group Male 
            147.4138             152.8387 
```

Identical t, df, p-value and confidence interval. The difference is that with base R, **you** had to check the assumptions and decide on `var.equal = TRUE` first.
{% endcapture %}
{% include question.html header="Check against base R" text=text %}

# **Welch's t-test**

{% capture text %}
**Clinical question:** Is heart rate at week 12 lower with Drug B than with Placebo?

First keep only those two arms. `droplevels()` removes the now-empty "Drug A" level so it does not appear in plots:

```r
placebo_vs_b <- trial |>
  filter(arm %in% c("Placebo", "Drug B")) |>
  mutate(arm = droplevels(arm))

res_hr <- run_diff(placebo_vs_b, outcome = "hr_week12", group = "arm")
res_hr
res_hr$assumptions
```

```r
=== Automatic Statistical Comparison ===

Test Used: Welch's t-test
Parametric: TRUE

Test Results:
  Statistic: 4.0333
  P-value: < 0.001 ***
  Effect size: large (0.902)

Data Summary:
   Group  n   Mean        SD Median
 Placebo 40 74.875  6.664823   74.5
  Drug B 40 67.200 10.021004   67.5

                    Check            Result    p-value Decision
1      Normality: Placebo Shapiro-Wilk test 0.78707347       OK
2       Normality: Drug B Shapiro-Wilk test 0.06006739       OK
3 Homogeneity of variance     Levene's test 0.03257180 VIOLATED
```

Both groups are normal, but Levene's test shows **unequal variances** (SD 6.7 vs 10.0), so pondeR used **Welch's t-test**, which does not assume equal variances. Drug B lowered heart rate by about **7.7 bpm** (p < 0.001, large effect).

Base R's `t.test()` uses Welch's test **by default**:

```r
t.test(hr_week12 ~ arm, data = placebo_vs_b)
```

```r
	Welch Two Sample t-test

data:  hr_week12 by arm
t = 4.0333, df = 67.856, p-value = 0.0001419
alternative hypothesis: true difference in means between group Placebo and group Drug B is not equal to 0
95 percent confidence interval:
  3.877686 11.472314
sample estimates:
mean in group Placebo  mean in group Drug B 
               74.875                67.200 
```
{% endcapture %}
{% include question.html header="Does Drug B lower heart rate?" text=text %}

{% capture text %}
`plot_diff()` takes the same arguments as `run_diff()` and draws a box plot (or a violin plot) with the test result on top:

```r
plot_diff(
  placebo_vs_b,
  outcome   = "hr_week12",
  group     = "arm",
  plot_type = "violin",
  xlab      = "Treatment arm",
  ylab      = "Heart rate at week 12 (bpm)"
)$plots[[1]]
```

{% include figure.html img="ponder/two_groups_hr_violin.png" alt="Violin plot of heart rate at week 12 for Placebo and Drug B" width="75%" %}

- The **subtitle** names the test, the **stars** show significance (\*\*\* p < 0.001), and **M=** shows each group's mean.
- `plot_diff()` returns a **list**. The figure is in `$plots`, so `$plots[[1]]` takes the first (here, the only) plot.

⚠️ **Look at the long tail at the bottom of Drug B.** One patient has a heart rate of **34 bpm**. In real data, always check values like this: is it a data entry error, or a real (and serious) bradycardia that should be reported as an adverse event?
{% endcapture %}
{% include question.html header="Visualize with plot_diff()" text=text %}

# **Mann-Whitney U test**

{% capture text %}
**Clinical question:** Do smokers have higher C-reactive protein (CRP) at baseline?

```r
res_crp <- run_diff(trial, outcome = "crp_baseline", group = "smoker")
res_crp
```

```r
=== Automatic Statistical Comparison ===

Test Used: Mann-Whitney U test (Wilcoxon rank-sum)
Parametric: FALSE

Test Results:
  Statistic: 1017.0000
  P-value: 0.0140 *
  Effect size: medium (-0.292)

Data Summary:
 Group  n     Mean       SD Median
    No 87 2.750575 2.427693    2.2
   Yes 33 3.981818 2.796924    3.5
```

CRP is **skewed** (you saw this on **[Checking Assumptions](assumptions.html)**), so pondeR used the non-parametric **Mann-Whitney U test**. Non-parametric tests compare **ranks** instead of means, so report **medians**: smokers **3.5 mg/L** vs non-smokers **2.2 mg/L** (p = 0.014).

The effect size for this test is the **rank-biserial correlation** (r = -0.29, medium). It means smokers **tend to have** higher CRP values than non-smokers.

Base R equivalent:

```r
wilcox.test(crp_baseline ~ smoker, data = trial)
```

```r
	Wilcoxon rank sum test with continuity correction

data:  crp_baseline by smoker
W = 1017, p-value = 0.01398
alternative hypothesis: true location shift is not equal to 0
```

```r
plot_diff(
  trial,
  outcome = "crp_baseline",
  group   = "smoker",
  xlab    = "Current smoker",
  ylab    = "Baseline CRP (mg/L)"
)$plots[[1]]
```

{% include figure.html img="ponder/two_groups_crp_smoker.png" alt="Box plot of baseline CRP for non-smokers and smokers" width="75%" %}

For non-parametric tests, the label on the plot shows the **median** (**Med=**) instead of the mean (**M=**). The default title is built from the column names. You will learn to change it on **[Exporting Tables and Figures](exporting.html)**.
{% endcapture %}
{% include question.html header="Do smokers have higher CRP?" text=text %}

{% capture text %}
| Situation | pondeR | Base R |
|:--|:--|:--|
| Student's t-test | `run_diff(data, outcome, group)` | `t.test(y ~ g, data, var.equal = TRUE)` |
| Welch's t-test | `run_diff(data, outcome, group)` | `t.test(y ~ g, data)` |
| Mann-Whitney U | `run_diff(data, outcome, group)` | `wilcox.test(y ~ g, data)` |
| Plot | `plot_diff(data, outcome, group)` | `ggplot() + geom_boxplot()` |

With pondeR, the code stays the same. **The data decide the test.**
{% endcapture %}
{% include question.html header="Summary: one function, three tests" text=text %}

{% capture text %}
1. Is **age** different between smokers and non-smokers? Which test did pondeR choose, and why?
2. Among patients on **Drug A or Drug B** only, is the 12-week **change in SBP** (`sbp_change`) different between the two drugs? Draw the plot too.
{% endcapture %}
{% capture solution %}
```r
# 1. Age by smoking status
run_diff(trial, outcome = "age", group = "smoker")
```

```r
=== Automatic Statistical Comparison ===

Test Used: Student's t-test
Parametric: TRUE

Test Results:
  Statistic: -1.1842
  P-value: 0.2387
  Effect size: small (-0.242)

Data Summary:
 Group  n     Mean       SD Median
    No 87 54.73563 8.798070     55
   Yes 33 56.87879 8.995685     58
```

Age is normal with similar variances in both groups, so **Student's t-test** was used. There is **no significant difference** (p = 0.24).

```r
# 2. Drug A vs Drug B
a_vs_b <- trial |>
  filter(arm %in% c("Drug A", "Drug B")) |>
  mutate(arm = droplevels(arm))

run_diff(a_vs_b, outcome = "sbp_change", group = "arm")
```

```r
=== Automatic Statistical Comparison ===

Test Used: Student's t-test
Parametric: TRUE

Test Results:
  Statistic: -3.2009
  P-value: 0.0020 **
  Effect size: medium (-0.716)

Data Summary:
  Group  n   Mean       SD Median
 Drug A 40 -13.85 5.894587    -13
 Drug B 40  -9.85 5.265027    -11
```

Drug A lowered SBP by **13.9 mmHg** on average and Drug B by **9.9 mmHg**. The difference is significant (p = 0.002) with a medium-to-large effect.

```r
plot_diff(a_vs_b, outcome = "sbp_change", group = "arm",
          xlab = "Treatment arm", ylab = "Change in SBP (mmHg)")$plots[[1]]
```
{% endcapture %}
{% include question.html header="Exercise: Two-group comparisons" text=text solution=solution %}

{% capture text %}
**Key Takeaways**

- `run_diff(data, outcome = , group = )` compares two independent groups and **chooses** between Student's t, Welch's t, and Mann-Whitney U.
- Always report the **effect size** (Cohen's d or rank-biserial r) with the p-value.
- Report **means** for t-tests and **medians** for Mann-Whitney U.
- `summary()` gives the full report, and `plot_diff()` gives a ready-made figure.
{% endcapture %}
{% include alert.html text=text color=secondary %}
