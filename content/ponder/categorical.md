---
section: Data Analysis with pondeR
nav_order: 8
title: Associations Between Categorical Variables
topics: chi-square test of independence, Fisher's exact test, McNemar's test, contingency table, Cramer's V, run_assoc, plot_bar
---

When **both** variables are categorical (for example, *treatment arm* and *had a side effect: Yes/No*), we no longer compare means. We compare **counts** in a **contingency table**.

| Situation | Test |
|:--|:--|
| Independent groups, all **expected** counts ≥ 5 | **Chi-square test of independence** |
| Independent groups, any **expected** count < 5 | **Fisher's exact test** |
| The **same patients** measured twice (Yes/No before and after) | **McNemar's test** |

pondeR's `run_assoc()` checks the expected counts and chooses between chi-square and Fisher for you.

{% capture text %}{% include ponder_setup.md %}{% endcapture %}
{% include question.html header="Setup for this page" text=text %}

# **Chi-square test of independence**

{% capture text %}
**Clinical question:** Is dizziness associated with the treatment arm?

Start with the contingency table:

```r
table(trial$dizziness, trial$arm)
```

```r
     
      Placebo Drug A Drug B
  No       38     33     24
  Yes       2      7     16
```

Then test it with `run_assoc()`. `var1` is the variable you are describing, `var2` is the grouping variable:

```r
res_dizzy <- run_assoc(trial, var1 = "dizziness", var2 = "arm")
res_dizzy
```

```r
=== Automatic Categorical Comparison ===

Test Used: Pearson's Chi-square test
Variables: dizziness vs. arm
Paired: FALSE

Test Results:
  X-squared: 15.2589
  P-value: < 0.001 ***
  Interpretation: Significant association detected.
  NA

Observed Frequencies:
    Placebo Drug A Drug B
No       38     33     24
Yes       2      7     16

Post-Hoc Tests (p-adjust: BH):
Significant comparisons:
 Group 1 Group 2      p-value Adjusted p-value
 Placebo  Drug B 0.0002966509     0.0008899528
```

**How to read it:**

- **Chi-square = 15.26, p < 0.001:** dizziness **is** associated with the treatment arm.
- **Post hoc:** pairwise Fisher's tests show that the difference is between **Placebo (5%)** and **Drug B (40%)**.

ℹ️ *The line showing only `NA` is where pondeR prints the strength of the association (Cramér's V). With recent versions of the `effectsize` package, it can show `NA`. Calculate it directly instead, as shown below.*
{% endcapture %}
{% include question.html header="Is dizziness linked to the drug?" text=text %}

{% capture text %}
The chi-square test compares the **observed** counts with the counts **expected** if dizziness had nothing to do with the arm:

```r
round(res_dizzy$expected_table, 1)
```

```r
    Placebo Drug A Drug B
No     31.7   31.7   31.7
Yes     8.3    8.3    8.3
```

All expected counts are ≥ 5, which is why pondeR chose chi-square rather than Fisher's exact test.

**Standardized residuals** show which cells drive the result. Values beyond **±1.96** are unusually high or low:

```r
round(res_dizzy$stdres, 2)
```

```r
    Placebo Drug A Drug B
No     3.02   0.64  -3.66
Yes   -3.02  -0.64   3.66
```

Drug B has **more** dizziness than expected (+3.66), and Placebo has **less** (-3.02).

**Effect size (Cramér's V)** measures the strength of the association from 0 (none) to 1 (perfect). The `effectsize` package is installed with pondeR:

```r
effectsize::cramers_v(table(trial$dizziness, trial$arm), adjust = FALSE)
```

```r
Cramer's V |       95% CI
-------------------------
0.36       | [0.19, 1.00]

- One-sided CIs: upper bound fixed at [1.00].
```

A Cramér's V of **0.36** is a **large** association. (By Cohen's guidelines for a table with 3 columns, about 0.07 is small, 0.21 medium, and 0.35 large.)

The full set of numbers is available with `summary(res_dizzy)`.
{% endcapture %}
{% include question.html header="Behind the result: expected counts, residuals, effect size" text=text %}

{% capture text %}
```r
chisq.test(table(trial$dizziness, trial$arm))
```

```r
	Pearson's Chi-squared test

data:  table(trial$dizziness, trial$arm)
X-squared = 15.259, df = 2, p-value = 0.0004859
```

Same chi-square value. The exact p-value is **0.0005**.
{% endcapture %}
{% include question.html header="Check against base R: chisq.test()" text=text %}

{% capture text %}
`plot_bar()` draws publication-ready bar charts. A **filled** bar chart shows the **percentage** within each arm:

```r
plot_bar(
  trial,
  x_axis       = "arm",
  by           = "dizziness",
  plot_type    = "filled",
  show_y_as    = "p",
  show_values  = TRUE,
  arrange_x    = c("Placebo", "Drug A", "Drug B"),
  x_axis_label = "Treatment arm",
  legend       = "Dizziness",
  title        = "Dizziness by treatment arm"
)
```

{% include figure.html img="ponder/categorical_dizziness_bar.png" alt="Filled bar chart showing the percentage of patients with dizziness in each arm" width="80%" %}

| Argument | Options |
|:--|:--|
| `plot_type` | `"stacked"`, `"dodged"` (side by side), `"filled"` (100%) |
| `show_y_as` | `"n"` (counts) or `"p"` (percentages) |
| `show_values` | `TRUE` writes the numbers on the bars |
| `arrange_x` | the order of the bars; without it, `plot_bar()` sorts them alphabetically |

The default colours are the **Okabe-Ito** palette, which is friendly to readers with colour blindness.
{% endcapture %}
{% include question.html header="Visualize with plot_bar()" text=text %}

# **Fisher's exact test**

{% capture text %}
**Clinical question:** Is dry cough associated with the treatment arm?

```r
res_cough <- run_assoc(trial, var1 = "dry_cough", var2 = "arm")
res_cough
```

```r
=== Automatic Categorical Comparison ===

Test Used: Fisher's Exact Test
Variables: dry_cough vs. arm
Paired: FALSE

Test Results:
  P-value: 0.0044 **
  Interpretation: Significant association detected.
  NA

Observed Frequencies:
    Placebo Drug A Drug B
No       39     30     38
Yes       1     10      2

Post-Hoc Tests (p-adjust: BH):
Significant comparisons:
 Group 1 Group 2     p-value Adjusted p-value
 Placebo  Drug A 0.006913407       0.02074022
  Drug A  Drug B 0.025204197       0.03780630
```

Dry cough is **rare** (only 13 patients), so the expected counts in the "Yes" row are only **4.3** per arm. That is below 5, so pondeR switched to **Fisher's exact test**, which does not rely on large counts.

Dry cough is clearly linked to **Drug A** (10 of 40 patients, 25%). A dry cough is a well-known side effect of one real class of blood-pressure drugs (ACE inhibitors), so a finding like this in a real trial would be clinically important.

Base R equivalent:

```r
fisher.test(table(trial$dry_cough, trial$arm))
```

```r
	Fisher's Exact Test for Count Data

data:  table(trial$dry_cough, trial$arm)
p-value = 0.004363
alternative hypothesis: two.sided
```

```r
plot_bar(trial, x_axis = "arm", by = "dry_cough", plot_type = "dodged",
         show_values = TRUE, arrange_x = c("Placebo", "Drug A", "Drug B"),
         x_axis_label = "Treatment arm",
         legend = "Dry cough", title = "Dry cough by treatment arm")
```

{% include figure.html img="ponder/categorical_cough_bar.png" alt="Side-by-side bar chart of dry cough counts in each arm" width="80%" %}
{% endcapture %}
{% include question.html header="Is dry cough linked to the drug?" text=text %}

# **McNemar's test (paired categories)**

{% capture text %}
**Clinical question:** Did more patients have **controlled** blood pressure (< 140 mmHg) at week 12 than at week 4?

The **same** 120 patients were classified twice, so the two Yes/No variables are **paired**. Use `paired = TRUE`:

```r
res_mc <- run_assoc(trial, var1 = "controlled_week4", var2 = "controlled_week12",
                    paired = TRUE)
res_mc
```

```r
=== Automatic Categorical Comparison ===

Test Used: McNemar's test
Variables: controlled_week4 vs. controlled_week12
Paired: TRUE

Test Results:
  McNemar's chi-squared: 12.8929
  P-value: < 0.001 ***
  Interpretation: Significant association detected.
  Odds Ratio: 6.000 (positive change) (95% CI: 2.082, 17.293)

Observed Frequencies:
    No Yes
No  65  24
Yes  4  27
```

**Read the table as week 4 (rows) by week 12 (columns):**

- 65 patients were uncontrolled at both visits, and 27 were controlled at both. These **concordant** pairs tell us nothing about change.
- **24** patients went from **uncontrolled to controlled**, while only **4** went the other way.

McNemar's test focuses on those **discordant** pairs (24 vs 4): significantly more patients **improved** than worsened (p < 0.001).

Base R equivalent:

```r
mcnemar.test(table(trial$controlled_week4, trial$controlled_week12))
```

```r
	McNemar's Chi-squared test with continuity correction

data:  table(trial$controlled_week4, trial$controlled_week12)
McNemar's chi-squared = 12.893, df = 1, p-value = 0.0003298
```
{% endcapture %}
{% include question.html header="Did BP control improve from week 4 to week 12?" text=text %}

{% capture text %}
1. Is **BP control at week 12** (`controlled_week12`) associated with the treatment arm? Which arms differ?
2. Is **smoking** associated with **sex**?
3. Draw a filled bar chart of BP control at week 12 by arm, with percentages.
{% endcapture %}
{% capture solution %}
```r
# 1. BP control by arm
run_assoc(trial, var1 = "controlled_week12", var2 = "arm")
```

```r
=== Automatic Categorical Comparison ===

Test Used: Pearson's Chi-square test
Variables: controlled_week12 vs. arm
Paired: FALSE

Test Results:
  X-squared: 16.1637
  P-value: < 0.001 ***
  Interpretation: Significant association detected.
  NA

Observed Frequencies:
    Placebo Drug A Drug B
No       33     16     20
Yes       7     24     20

Post-Hoc Tests (p-adjust: BH):
Significant comparisons:
 Group 1 Group 2      p-value Adjusted p-value
 Placebo  Drug A 0.0001876636     0.0005629909
 Placebo  Drug B 0.0041069127     0.0061603691
```

Yes. BP was controlled in **17.5%** on Placebo, **60%** on Drug A, and **50%** on Drug B. Both drugs differ from Placebo; Drug A and Drug B do not differ significantly from each other.

```r
# 2. Smoking by sex
run_assoc(trial, var1 = "smoker", var2 = "sex")
```

```r
=== Automatic Categorical Comparison ===

Test Used: Pearson's Chi-square test
Variables: smoker vs. sex
Paired: FALSE

Test Results:
  X-squared: 0.0000
  P-value: 1.0000
  Interpretation: No significant association detected.
  NA

Observed Frequencies:
    Female Male
No      42   45
Yes     16   17
```

No association (p = 1.00): about 28% of both women and men smoke.

```r
# 3. Filled bar chart
plot_bar(trial, x_axis = "arm", by = "controlled_week12",
         plot_type = "filled", show_y_as = "p", show_values = TRUE,
         arrange_x = c("Placebo", "Drug A", "Drug B"),
         x_axis_label = "Treatment arm", legend = "BP controlled")
```
{% endcapture %}
{% include question.html header="Exercise: Categorical associations" text=text solution=solution %}

{% capture text %}
**Key Takeaways**

- Use `run_assoc(data, var1 = , var2 = )` when both variables are categorical.
- pondeR chooses **chi-square** when all expected counts are ≥ 5 and **Fisher's exact test** otherwise, then runs **post hoc** pairwise tests.
- Use `paired = TRUE` (**McNemar's test**) when the same patients are classified twice.
- Report the **percentages** and an effect size (**Cramér's V**), not just the p-value.
- `plot_bar()` draws stacked, dodged, or filled bar charts.
{% endcapture %}
{% include alert.html text=text color=secondary %}
