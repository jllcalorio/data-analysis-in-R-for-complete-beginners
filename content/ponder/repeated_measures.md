---
section: Data Analysis with pondeR
nav_order: 7
title: Repeated Measures
topics: repeated measures ANOVA, mixed ANOVA, sphericity, Mauchly, Greenhouse-Geisser, Friedman test
---

Our trial measured blood pressure **three times** in every patient: at baseline, week 4, and week 12. A paired t-test can only compare **two** time points. For three or more, we need a **repeated measures ANOVA**, the "paired" version of one-way ANOVA.

| Design | Test |
|:--|:--|
| One group, 3+ time points | **One-way repeated measures (RM) ANOVA** |
| Several groups, 3+ time points | **Mixed ANOVA** (group = between-subjects, time = within-subjects) |
| One group, 3+ time points, normality badly violated | **Friedman test** (non-parametric) |

{% capture text %}{% include ponder_setup.md %}{% endcapture %}
{% include question.html header="Setup for this page" text=text %}

{% capture text %}
Stack all three SBP columns into long format, keeping `arm` so we can use it later:

```r
sbp_long <- trial |>
  select(patient_id, arm, sbp_baseline, sbp_week4, sbp_week12) |>
  pivot_longer(
    cols         = c(sbp_baseline, sbp_week4, sbp_week12),
    names_to     = "time",
    names_prefix = "sbp_",
    values_to    = "sbp"
  ) |>
  mutate(time = factor(time, levels = c("baseline", "week4", "week12")))

head(sbp_long, 6)
```

```r
# A tibble: 6 × 4
  patient_id arm     time       sbp
  <chr>      <fct>   <fct>    <dbl>
1 P001       Placebo baseline   145
2 P001       Placebo week4      144
3 P001       Placebo week12     144
4 P002       Placebo baseline   170
5 P002       Placebo week4      176
6 P002       Placebo week12     162
```

Every patient now has **three rows**, one per visit. The `factor()` step keeps the time points in **chronological** order instead of alphabetical order.
{% endcapture %}
{% include question.html header="Reshape to long format" text=text %}

# **One-way repeated measures ANOVA**

{% capture text %}
**Clinical question:** In the Drug A arm, does SBP change across baseline, week 4, and week 12?

Use `within` for the **time** variable and `subject_id` for the **patient**:

```r
drug_a_long3 <- sbp_long |> filter(arm == "Drug A")

res_rm <- run_diff(
  drug_a_long3,
  outcome    = "sbp",
  within     = "time",
  subject_id = "patient_id"
)
res_rm
```

```r
=== Automatic Statistical Comparison ===

Test Used: One-way Repeated Measures ANOVA
Parametric: TRUE

Test Results:
  Statistic: 92.0480
  P-value: < 0.001 ***
  Effect size: large (ges = 0.188)

ANOVA Table (all effects):
      Effect DFn DFd        SSn       SSd        F        p p<.05   ges
 (Intercept)   1  39 2471931.08 14902.592 6469.030 5.87e-45     * 0.993
        time   2  78    3838.85  1626.483   92.048 2.96e-21     * 0.188


Post-Hoc Tests (Pairwise t-test (paired)):
Significant comparisons:
  Group 1 Group 2 Effect Adjusted p-value Significance
 baseline   week4   time     8.048935e-09          ***
 baseline  week12   time     3.577794e-17          ***
    week4  week12   time     1.065334e-06          ***
```

**How to read it:**

- Look at the **`time`** row of the ANOVA table (ignore the `(Intercept)` row). **F(2, 78) = 92.05, p < 0.001**: SBP is not the same at all three visits.
- **ges** is the **generalized eta-squared**, the effect size for repeated measures (0.188, large).
- The **post hoc** paired t-tests show that SBP fell between **every** pair of visits.

See the size of each drop:

```r
res_rm$posthoc_result[, c("Group 1", "Group 2", "Estimate",
                          "Adjusted p-value", "Significance")]
```

```r
   Group 1 Group 2 Estimate Adjusted p-value Significance
1 baseline   week4    7.225     8.048935e-09          ***
2 baseline  week12   13.850     3.577794e-17          ***
3    week4  week12    6.625     1.065334e-06          ***
```

SBP fell **7.2 mmHg** by week 4 and **13.9 mmHg** by week 12.
{% endcapture %}
{% include question.html header="Does SBP change over time on Drug A?" text=text %}

{% capture text %}
Repeated measures ANOVA assumes **sphericity**: the differences between every pair of time points have similar variance. pondeR tests it with **Mauchly's test**:

```r
res_rm$sphericity
res_rm$assumptions
```

```r
  Effect     W     p p<.05
1   time 0.929 0.249      

                       Check                Result      p-value Decision
1     Normality of residuals Lilliefors (K-S) test 6.743909e-02       OK
2 Sphericity (Mauchly): time            W = 0.9290 2.490000e-01       OK
3           GG epsilon: time          eps = 0.9340 5.170000e-20     INFO
```

- **Mauchly's p = 0.249:** sphericity holds, so no correction is needed.
- If sphericity **is** violated (p < 0.05), pondeR automatically applies the **Greenhouse-Geisser (GG) correction**. It reduces the degrees of freedom to make the test more cautious. You will see this in the next card and in the exercise.
{% endcapture %}
{% include question.html header="Sphericity: Mauchly's test" text=text %}

# **Mixed ANOVA: arm × time**

{% capture text %}
**Clinical question:** Does SBP change **differently over time** depending on the treatment arm?

This is the most complete analysis of the trial. Add `group = "arm"` to the same call, using **all 120 patients**:

```r
res_mixed <- run_diff(
  sbp_long,
  outcome    = "sbp",
  group      = "arm",
  within     = "time",
  subject_id = "patient_id"
)
res_mixed$anova_table
res_mixed$sphericity
```

```r
       Effect  DFn    DFd         SSn       SSd         F         p p<.05   ges
1 (Intercept) 1.00 117.00 7646628.025 38380.592 23310.101 1.69e-136     * 0.994
2         arm 2.00 117.00    2973.050 38380.592     4.532  1.30e-02     * 0.064
3        time 1.57 183.19    4609.117  5007.533   107.691  4.08e-27     * 0.096
4    arm:time 3.13 183.19    1332.683  5007.533    15.569  2.53e-09     * 0.030

    Effect     W        p p<.05
1     time 0.723 6.56e-09     *
2 arm:time 0.723 6.56e-09     *
```

**There are three effects to read:**

| Effect | Question it answers | Result |
|:--|:--|:--|
| `arm` | Averaged over all visits, do the arms differ? | Yes (p = 0.013) |
| `time` | Averaged over all arms, does SBP change over time? | Yes (p < 0.001) |
| **`arm:time`** (the **interaction**) | Does the change over time **depend on the arm**? | **Yes (p < 0.001)** |

The **interaction** is the key result for a trial: SBP fell **faster on the drugs** than on placebo.

Mauchly's test was significant (p < 0.001), so pondeR applied the **Greenhouse-Geisser correction**. That is why the degrees of freedom are decimals (1.57 and 183.19 instead of 2 and 234). pondeR also tells you this in the `Warnings:` section of the printed result.

💡 When the interaction is significant, follow it up by analysing **each arm separately** with a one-way RM ANOVA (as you did for Drug A above, and will do for Placebo in the exercise).
{% endcapture %}
{% include question.html header="Do the arms change differently over time?" text=text %}

{% capture text %}
The best way to see an interaction is a **profile plot**: mean SBP at each visit, one line per arm. Summarise with `dplyr`, then plot with `ggplot2`:

```r
sbp_means <- sbp_long |>
  group_by(arm, time) |>
  summarise(mean_sbp = mean(sbp),
            se       = sd(sbp) / sqrt(n()),
            .groups  = "drop")

ggplot(sbp_means, aes(x = time, y = mean_sbp, color = arm, group = arm)) +
  geom_line(linewidth = 1) +
  geom_point(size = 2.5) +
  geom_errorbar(aes(ymin = mean_sbp - se, ymax = mean_sbp + se), width = 0.1) +
  labs(title    = "Mean systolic BP over time by treatment arm",
       subtitle = "Points are means; error bars are ± 1 standard error",
       x = "Time point", y = "Systolic BP (mmHg)", color = "Arm") +
  theme_classic()
```

{% include figure.html img="ponder/rm_profile_plot.png" alt="Profile plot of mean systolic BP at baseline, week 4 and week 12 for each arm" width="85%" %}

All three arms **start** at about 150 mmHg. The lines then **spread apart**: the placebo line is almost flat, while the Drug A and Drug B lines fall steeply. Lines that are **not parallel** are what a significant interaction looks like.
{% endcapture %}
{% include question.html header="Visualize the interaction: a profile plot" text=text %}

# **Friedman test (non-parametric)**

{% capture text %}
If the residuals of a repeated measures design are **clearly not normal** (for example, a skewed lab value measured three times), use the **Friedman test**, the non-parametric version of the one-way RM ANOVA.

⚠️ **pondeR's `run_diff()` always fits a repeated measures ANOVA for `within` designs**, even if you set `test_type = "nonparametric"`. For the Friedman test, use base R's `friedman.test()`. The formula reads *"sbp, by time, within each patient"*:

```r
friedman.test(sbp ~ time | patient_id, data = drug_a_long3)
```

```r
	Friedman rank sum test

data:  sbp and time and patient_id
Friedman chi-squared = 60.843, df = 2, p-value = 6.14e-14
```

If the Friedman test is significant, follow it with **pairwise Wilcoxon signed-rank tests**:

```r
pairwise.wilcox.test(drug_a_long3$sbp, drug_a_long3$time,
                     paired = TRUE, p.adjust.method = "BH")
```

```r
	Pairwise comparisons using Wilcoxon signed rank test with continuity correction 

data:  drug_a_long3$sbp and drug_a_long3$time 

       baseline week4  
week4  1.5e-06  -      
week12 1.1e-07  9.2e-06

P value adjustment method: BH 
```

R also prints warnings that it "cannot compute exact p-value with ties". These are harmless (see **Paired Measurements**).

The conclusion matches the RM ANOVA: SBP differs between every pair of visits.
{% endcapture %}
{% include question.html header="When normality fails: the Friedman test" text=text %}

{% capture text %}
Run a one-way repeated measures ANOVA on the **Placebo** arm.

1. Is sphericity met?
2. Did SBP change significantly over the three visits?
3. Compare with the paired t-test from the **Paired Measurements** exercise (baseline vs week 12 on placebo, p = 0.011). Why might the answers differ?
{% endcapture %}
{% capture solution %}
```r
res_placebo <- run_diff(
  sbp_long |> filter(arm == "Placebo"),
  outcome    = "sbp",
  within     = "time",
  subject_id = "patient_id"
)
res_placebo
res_placebo$sphericity
```

```r
=== Automatic Statistical Comparison ===

Test Used: One-way Repeated Measures ANOVA
Parametric: TRUE

Test Results:
  Statistic: 2.7090
  P-value: 0.0950
  Effect size: small (ges = 0.010)

ANOVA Table (all effects):
      Effect  DFn   DFd        SSn       SSd        F        p p<.05   ges
 (Intercept) 1.00 39.00 2692804.80 11365.867 9239.893 5.81e-48     * 0.995
        time 1.34 52.07     137.15  1974.183    2.709 9.50e-02       0.010

Warnings:
  - Sphericity violated for 'time' (Mauchly p = 0.0000). GG correction applied.

  Effect     W        p p<.05
1   time 0.502 2.06e-06     *
```

1. **No.** Mauchly's W = 0.50, p < 0.001, so pondeR applied the **Greenhouse-Geisser correction** (notice DFn = 1.34 instead of 2).
2. **No.** F = 2.71, p = 0.095. SBP did not change significantly across the three visits.
3. The RM ANOVA asks a **broader** question (are **all three** visits equal?) and the GG correction makes it more cautious. The small placebo drop happens mostly at week 12, so the paired t-test that targets exactly baseline vs week 12 detects it, while the overall test does not. Decide **before** analysing which comparison answers your research question.
{% endcapture %}
{% include question.html header="Exercise: The placebo arm over time" text=text solution=solution %}

{% capture text %}
**Key Takeaways**

- Use **repeated measures ANOVA** for 3+ measurements on the same patients: `run_diff(..., within = "time", subject_id = "patient_id")`.
- Add `group = "arm"` for a **mixed ANOVA**. The **arm × time interaction** tells you whether the arms change differently over time.
- pondeR checks **sphericity** with Mauchly's test and applies the **Greenhouse-Geisser** correction when needed.
- For non-normal repeated measures, use `friedman.test()` from base R.
{% endcapture %}
{% include alert.html text=text color=secondary %}
