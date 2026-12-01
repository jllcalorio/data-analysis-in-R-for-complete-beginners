---
section: Data Analysis with pondeR
nav_order: 13
title: Capstone Exercises with Solutions
topics: exercises, capstone, practice
---

Time to put everything together. Try each exercise **on your own first**, then click **View Solution** to check your work.

- **Part A** revisits `sample_patients.csv` from **[Data Analysis with R](../data%20analysis/intro.html)**, so you can compare pondeR with what you did in base R.
- **Part B** analyses the hypertension trial at **week 4**, which the lesson pages did not cover.
- **Part C** asks you to write up the results the way you would in a paper.

{% capture text %}{% include ponder_setup.md %}

For Part A, also load the patient data from the previous section:

```r
df <- read_csv("https://raw.githubusercontent.com/jllcalorio/data-analysis-in-R-for-complete-beginners/main/sample_patients.csv")
```
{% endcapture %}
{% include question.html header="Setup for this page" text=text %}

# **Part A: Revisit sample_patients.csv**

{% capture text %}
Does **fasting glucose** (`Glucose`) differ between the three `Diagnosis` groups? Which test did pondeR choose, and why?
{% endcapture %}
{% capture solution %}
```r
res_glu <- run_diff(df, outcome = "Glucose", group = "Diagnosis")
res_glu
res_glu$assumptions
```

```r
=== Automatic Statistical Comparison ===

Test Used: Kruskal-Wallis test
Parametric: FALSE

Test Results:
  Statistic: 1.3128
  P-value: 0.5187
  Effect size: small (0.013)

Data Summary:
        Group  n     Mean       SD Median
     Diabetes 36 142.4722 37.35734  143.5
      Healthy 23 131.4348 36.67403  136.0
 Hypertension 41 136.4390 35.69737  143.0

                    Check                Result     p-value Decision
1    Normality: residuals Lilliefors (K-S) test 0.008075878 VIOLATED
2 Homogeneity of variance         Levene's test 0.724340125       OK
```

The residuals were **not normal** (p = 0.008), so pondeR chose the **Kruskal-Wallis test**. Glucose does **not** differ between the groups (p = 0.52). (In this simulated dataset, glucose values were drawn evenly between 70 and 200, a flat shape that is not normal.)
{% endcapture %}
{% include question.html header="A1. Glucose by diagnosis" text=text solution=solution %}

{% capture text %}
On the **[Statistical Analysis](../data%20analysis/statistical_analysis.html)** page, you created `High_BP` (blood pressure ≥ 140) and ran `chisq.test()`, getting **p = 0.0520**. Repeat the test with `run_assoc()`. Do you get the same answer?
{% endcapture %}
{% capture solution %}
```r
df <- df |> mutate(High_BP = if_else(Blood_Pressure >= 140, "High", "Normal"))

run_assoc(df, var1 = "High_BP", var2 = "Diagnosis")
```

```r
=== Automatic Categorical Comparison ===

Test Used: Pearson's Chi-square test
Variables: High_BP vs. Diagnosis
Paired: FALSE

Test Results:
  X-squared: 5.9137
  P-value: 0.0520
  Interpretation: No significant association detected.
  NA

Observed Frequencies:
       Diabetes Healthy Hypertension
High         18       8           27
Normal       18      15           14
```

Yes: the same **p = 0.0520**. pondeR also confirmed that all expected counts were at least 5, so chi-square (not Fisher) was the right test. The result is **not** significant at α = 0.05.
{% endcapture %}
{% include question.html header="A2. High blood pressure by diagnosis" text=text solution=solution %}

{% capture text %}
On the **[Statistical Analysis](../data%20analysis/statistical_analysis.html)** page, you ran `cor()` on `Age`, `Glucose`, and `Blood_Pressure`, which uses Pearson's r for every pair. Run `run_correl()` on the same three columns. Which method does pondeR use for each pair, and are any correlations significant?
{% endcapture %}
{% capture solution %}
```r
run_correl(df |> select(Age, Glucose, Blood_Pressure), summary_table_only = TRUE)
```

```r
  Variable 1     Variable 2 Correlation  Method p-value Adjusted p-value
1        Age        Glucose -0.09833488 Kendall 0.15174           0.2276
2        Age Blood_Pressure -0.06351177 Kendall 0.35552           0.3555
3    Glucose Blood_Pressure  0.19483324 Pearson 0.05208           0.1562
```

*(Columns trimmed to fit.)*

pondeR used **Kendall's tau** for the pairs involving **Age** (not normal) and **Pearson's r** for Glucose with Blood Pressure. **None** of the correlations is significant, especially after adjusting for testing three pairs. Note that Kendall's tau is on a different scale from Pearson's r, which is why the Age correlations differ slightly from the `cor()` values you saw before.
{% endcapture %}
{% include question.html header="A3. Correlations in the patient data" text=text solution=solution %}

# **Part B: The trial at week 4**

{% capture text %}
Does **SBP at week 4** (`sbp_week4`) differ between the three arms? If so, which arms differ?
{% endcapture %}
{% capture solution %}
```r
run_diff(trial, outcome = "sbp_week4", group = "arm")
```

```r
=== Automatic Statistical Comparison ===

Test Used: One-way ANOVA
Parametric: TRUE

Test Results:
  Statistic: 4.4824
  P-value: 0.0133 *
  Effect size: medium (0.071)

Data Summary:
   Group  n    Mean       SD Median
 Placebo 40 150.075 10.70918    150
  Drug A 40 143.325 12.79501    144
  Drug B 40 143.250 11.52200    144


Post-Hoc Tests (Tukey HSD):
Significant comparisons:
 Group 1 Group 2 Adjusted p-value Significance
 Placebo  Drug A       0.02981040            *
 Placebo  Drug B       0.02764786            *
```

Yes (one-way ANOVA, p = 0.013). Already by week 4, **both drugs** have lower SBP than placebo (about 143 vs 150 mmHg). Drug A and Drug B do not differ from each other at week 4.
{% endcapture %}
{% include question.html header="B1. SBP at week 4" text=text solution=solution %}

{% capture text %}
Is **BP control at week 4** (`controlled_week4`) associated with the treatment arm?
{% endcapture %}
{% capture solution %}
```r
run_assoc(trial, var1 = "controlled_week4", var2 = "arm")
```

```r
=== Automatic Categorical Comparison ===

Test Used: Pearson's Chi-square test
Variables: controlled_week4 vs. arm
Paired: FALSE

Test Results:
  X-squared: 5.8282
  P-value: 0.0543
  Interpretation: No significant association detected.
  NA

Observed Frequencies:
    Placebo Drug A Drug B
No       35     28     26
Yes       5     12     14
```

Not quite (p = 0.054). Control rates were 12.5% (Placebo), 30% (Drug A), and 35% (Drug B). The trend is in the expected direction, but at week 4 the difference is **not** statistically significant.
{% endcapture %}
{% include question.html header="B2. BP control at week 4" text=text solution=solution %}

{% capture text %}
Fit a logistic regression for **BP control at week 4** with `arm`, `age`, and `bmi` as predictors. Compare the result for `arm` with exercise B2. Why might they differ?
{% endcapture %}
{% capture solution %}
```r
run_logreg(trial, y = "controlled_week4", indep = c("arm", "age", "bmi"), ref = "No") |>
  select(Predictor, OR, `95% CI lower`, `95% CI upper`, `p-value`, Significance)
```

```r
    Predictor          OR 95% CI lower 95% CI upper     p-value Significance
1 (Intercept) 154.7336057    1.2785365 1.872648e+04 0.039362215            *
2   armDrug A   3.7664572    1.1058608 1.282820e+01 0.033930866            *
3   armDrug B   3.9467876    1.1835637 1.316121e+01 0.025468250            *
4         age   0.9670312    0.9183936 1.018245e+00 0.202922245             
5         bmi   0.8158698    0.7128703 9.337511e-01 0.003122095           **
```

After adjusting for age and BMI, **both drugs** significantly increase the odds of BP control at week 4 (Drug A OR = 3.8, Drug B OR = 3.9). **BMI** is also important: each extra kg/m² **lowers** the odds of control by about 18% (OR = 0.82, p = 0.003).

The chi-square test in B2 ignored BMI. Because BMI strongly affects blood pressure, it adds "noise" to the comparison. **Adjusting** for it in the regression removes that noise and makes the drug effect easier to detect. This is one reason why adjusted analyses are common in clinical research.
{% endcapture %}
{% include question.html header="B3. Predictors of BP control at week 4" text=text solution=solution %}

{% capture text %}
Among patients on **Drug A or Drug B** only, is the 12-week change in SBP (`sbp_change`) correlated with `age`, `bmi`, or `sbp_baseline`? In other words, do some patients respond better than others?
{% endcapture %}
{% capture solution %}
```r
drugs <- trial |> filter(arm != "Placebo")

run_correl(drugs |> select(sbp_change, age, bmi, sbp_baseline),
           y = "sbp_change", summary_table_only = TRUE)
```

```r
  Variable 1   Variable 2 Correlation  Method p-value Adjusted p-value
1 sbp_change          age -0.14313588 Pearson  0.2053           0.6159
2 sbp_change          bmi  0.01399167 Pearson  0.9032           0.9032
3 sbp_change sbp_baseline  0.02058751 Pearson  0.8562           0.9032
```

*(Columns trimmed to fit.)*

**No.** None of the correlations is significant. In this trial, the response to the drugs did not depend on age, BMI, or starting blood pressure.
{% endcapture %}
{% include question.html header="B4. Who responds best?" text=text solution=solution %}

{% capture text %}
Within the **Drug A** arm, did women and men have a different 12-week change in SBP?
{% endcapture %}
{% capture solution %}
```r
drug_a <- trial |> filter(arm == "Drug A")

run_diff(drug_a, outcome = "sbp_change", group = "sex")
```

```r
=== Automatic Statistical Comparison ===

Test Used: Student's t-test
Parametric: TRUE

Test Results:
  Statistic: -0.5675
  P-value: 0.5737
  Effect size: very small (-0.181)

Data Summary:
  Group  n      Mean       SD Median
 Female 17 -14.47059 4.718549    -15
   Male 23 -13.39130 6.699655    -11
```

No difference (p = 0.57). Women and men responded similarly to Drug A.

⚠️ With only 17 women and 23 men, this **subgroup analysis** has little power to detect a modest difference. "No significant difference" is **not** the same as "no difference". Subgroup analyses should be planned in advance and interpreted cautiously.
{% endcapture %}
{% include question.html header="B5. Subgroup analysis: sex within Drug A" text=text solution=solution %}

# **Part C: Write it up**

{% capture text %}
Using the results from the lesson pages of this section, write a short **Results** paragraph (4 to 6 sentences) for a manuscript. Include:

- the **primary outcome** (change in SBP at week 12) with the test, means, and p-value,
- **BP control** at week 12,
- the main **side effects**, and
- the result of the **logistic regression**.
{% endcapture %}
{% capture solution %}
Here is one example. Yours may be worded differently, but it should contain the same numbers.

> *"Baseline characteristics were similar across the three arms (Table 1). After 12 weeks, mean systolic BP fell by 2.6 mmHg with placebo, 13.9 mmHg with Drug A, and 9.9 mmHg with Drug B (one-way ANOVA, F(2, 117) = 39.37, p < 0.001, η² = 0.40); Tukey post hoc tests showed that both drugs differed from placebo and from each other (all adjusted p ≤ 0.007). BP was controlled (< 140 mmHg) at week 12 in 17.5%, 60.0%, and 50.0% of patients, respectively (χ²(2) = 16.16, p < 0.001). After adjusting for age, sex, BMI, and smoking, the odds of BP control were higher with Drug A (OR 8.38, 95% CI 2.77–25.31) and Drug B (OR 4.89, 95% CI 1.69–14.20) than with placebo. Dizziness was more frequent with Drug B (40% vs 5% with placebo; χ²(2) = 15.26, p < 0.001), and dry cough with Drug A (25% vs 2.5% with placebo; Fisher's exact test, p = 0.004)."*

**Tips for writing results:**

- Report the **direction and size** of each effect, not just the p-value.
- Name the **test** used, and give the **test statistic** and degrees of freedom when possible.
- Give **confidence intervals** for the key estimates.
- Write p-values to 2 or 3 decimal places, or as **p < 0.001**. Never write "p = 0.000".
{% endcapture %}
{% include question.html header="C1. A results paragraph" text=text solution=solution %}

{% capture text %}
**Good job!** You have now run a complete statistical analysis of a clinical trial, from Table 1 to a forest plot. The same workflow (**look → check assumptions → test → effect size → visualize → export**) applies to your own research data.
{% endcapture %}
{% include alert.html text=text color=secondary %}
