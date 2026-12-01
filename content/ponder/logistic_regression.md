---
section: Data Analysis with pondeR
nav_order: 11
title: Logistic Regression
topics: logistic regression, odds ratio, crude, adjusted, confounders, Firth, VIF, run_logreg, plot_oddsratio
---

When the outcome is **binary** (Yes/No, disease/healthy, controlled/uncontrolled), linear regression no longer fits. **Logistic regression** models the **odds** of the outcome and reports **odds ratios (OR)**:

| Odds ratio | Meaning |
|:--|:--|
| **OR = 1** | no association |
| **OR > 1** | **higher** odds of the outcome |
| **OR < 1** | **lower** odds of the outcome |

If the **95% CI of the OR includes 1**, the association is **not** statistically significant.

pondeR's `run_logreg()` fits the model and returns a tidy table with **ORs, 95% CIs, p-values, VIFs, and model-fit statistics**.

{% capture text %}{% include ponder_setup.md %}{% endcapture %}
{% include question.html header="Setup for this page" text=text %}

{% capture text %}
**Clinical question:** Which factors are associated with **BP control at week 12** (SBP < 140 mmHg)?

```r
count(trial, controlled_week12)
```

```r
# A tibble: 2 × 2
  controlled_week12     n
  <chr>             <int>
1 No                   69
2 Yes                  51
```

51 of 120 patients (43%) reached BP control.

In `run_logreg()`:

- `y` is the **outcome** column,
- `indep` lists the **predictors**, and
- `ref` is the **reference category of the outcome**. With `ref = "No"`, the model estimates the odds of **"Yes"** (controlled).
{% endcapture %}
{% include question.html header="The outcome: BP control at week 12" text=text %}

{% capture text %}
First, look at each predictor **on its own** with `crude = TRUE`. This fits one simple model per predictor and gives **crude (unadjusted) ORs**:

```r
crude <- run_logreg(
  trial,
  y     = "controlled_week12",
  indep = c("arm", "age", "sex", "bmi", "smoker"),
  ref   = "No",
  crude = TRUE
)

crude |>
  filter(!is.na(OR), Predictor != "(Intercept)") |>
  select(Predictor, OR, `95% CI lower`, `95% CI upper`, `p-value`)
```

```r
  Predictor        OR 95% CI lower 95% CI upper      p-value
1 armDrug A 7.0714286    2.5191200    19.850227 0.0002036994
2 armDrug B 4.7142857    1.6925353    13.130887 0.0030090261
3       age 0.9709041    0.9310949     1.012415 0.1668728830
4   sexMale 0.7251462    0.3507898     1.499009 0.3857203112
5       bmi 0.9427839    0.8544049     1.040305 0.2407271359
6 smokerYes 0.7032967    0.3080314     1.605766 0.4033738813
```

pondeR separates the models with **blank rows** and includes each model's intercept, so we used `filter()` to keep only the predictor rows. Column names with spaces need **backticks** in `select()`.

Only the **treatment arm** is significant on its own.
{% endcapture %}
{% include question.html header="Crude odds ratios: one predictor at a time" text=text %}

{% capture text %}
Now put **all predictors in one model**. Each OR is then **adjusted** for the others:

```r
adjusted <- run_logreg(
  trial,
  y     = "controlled_week12",
  indep = c("arm", "age", "sex", "bmi", "smoker"),
  ref   = "No"
)

adjusted |>
  select(Predictor, OR, `95% CI lower`, `95% CI upper`, `p-value`, Significance, VIF)
```

```r
    Predictor         OR 95% CI lower 95% CI upper      p-value Significance
1 (Intercept) 23.6824114    0.3356217  1671.097746 0.1450491703             
2   armDrug A  8.3759360    2.7722635    25.306507 0.0001649415          ***
3   armDrug B  4.8935942    1.6867942    14.196909 0.0034772272           **
4         age  0.9589050    0.9136706     1.006379 0.0887458364             
5     sexMale  0.7066607    0.3044908     1.640015 0.4189227697             
6         bmi  0.9218813    0.8204868     1.035806 0.1712487085             
7   smokerYes  0.5370230    0.2062169     1.398497 0.2029685857             
       VIF
1       NA
2 1.096737
3 1.096737
4 1.044901
5 1.076061
6 1.134514
7 1.058630
```

**How to read it** (ignore the intercept row):

- **Drug A: OR = 8.38** (95% CI 2.77 to 25.31, p < 0.001). Compared with **placebo**, patients on Drug A had about **8 times the odds** of reaching BP control, after adjusting for age, sex, BMI, and smoking.
- **Drug B: OR = 4.89** (95% CI 1.69 to 14.20, p = 0.003). About **5 times the odds**.
- **Age, sex, BMI, smoking:** all CIs include 1, so none is significantly associated with BP control once the arm is accounted for.
- **VIF** values are all near 1: no multicollinearity problem.

⚠️ An odds ratio is **not** a risk ratio. "8 times the odds" does **not** mean "8 times as likely". When the outcome is common (here 43%), the OR is much larger than the risk ratio. On placebo, 17.5% were controlled; on Drug A, 60% were. That is about **3.4 times** the risk.
{% endcapture %}
{% include question.html header="Adjusted odds ratios: all predictors together" text=text %}

{% capture text %}
`run_logreg()` also reports how well the model fits. The values are in the first row of the table, and in the `model_metrics` attribute:

```r
attr(adjusted, "model_metrics")[, c("N", "AIC", "Nagelkerke R2", "Tjur R2", "Firth Corrected")]
```

```r
    N      AIC Nagelkerke R2   Tjur R2 Firth Corrected
1 117 150.1569     0.2449384 0.1905609           FALSE
```

- **N = 117:** the 3 patients with missing BMI were dropped.
- **Nagelkerke R²** and **Tjur R²** are "pseudo R-squared" measures (0 = no explanatory power, 1 = perfect). About 0.19 to 0.24 is modest, which is typical for clinical outcomes.
- **AIC** is useful for **comparing** models: lower is better.
- **Firth Corrected = FALSE:** see the next card.
{% endcapture %}
{% include question.html header="How well does the model fit?" text=text %}

{% capture text %}
Sometimes a predictor **perfectly** separates the outcome. For example, if **no** placebo patient had a side effect, the OR for the drug would be infinite, and an ordinary logistic regression fails or gives absurd results.

pondeR detects this automatically and switches to **Firth's penalized logistic regression**, which gives sensible estimates. The `Firth Corrected` column tells you whether this happened. You do not need to do anything.
{% endcapture %}
{% include question.html header="Firth's correction for rare events" text=text %}

{% capture text %}
In a trial, the treatment arm is the **exposure of interest**, and age and sex are variables we want to **adjust for**. Put them in `confounders`:

```r
run_logreg(
  trial,
  y           = "controlled_week12",
  confounders = c("age", "sex"),
  indep       = "arm",
  ref         = "No"
) |>
  select(Predictor, OR, `95% CI lower`, `95% CI upper`, `p-value`)
```

```r
    Predictor        OR 95% CI lower 95% CI upper     p-value
1 (Intercept) 2.2610066    0.1605234    31.846771 0.545516323
2         age 0.9607341    0.9166443     1.006945 0.094676558
3     sexMale 0.6314932    0.2831259     1.408503 0.261402042
4   armDrug A 8.1782715    2.7949652    23.930217 0.000124930
5   armDrug B 5.1261497    1.7965216    14.626827 0.002249879
```

To change the **reference level** of a categorical predictor, use `ref_levels`, for example `ref_levels = list("sex" ~ "Male")`.
{% endcapture %}
{% include question.html header="Confounders and reference levels" text=text %}

{% capture text %}
A **forest plot** shows all ORs and CIs at a glance. Remove the intercept row first, then pass the column names to `plot_oddsratio()`:

```r
or_data <- adjusted |> filter(Predictor != "(Intercept)")

plot_oddsratio(
  or_data,
  or          = "OR",
  low         = "95% CI lower",
  high        = "95% CI upper",
  feature_col = "Predictor",
  plot_title  = "Adjusted odds of BP control at week 12"
)
```

{% include figure.html img="ponder/logreg_oddsratio.png" alt="Forest plot of adjusted odds ratios for BP control at week 12" width="85%" %}

- The **dashed line** at OR = 1 means "no association".
- **Red** points (OR > 1) increase the odds; **blue** points (OR < 1) decrease them.
- If a CI **crosses** the dashed line, that predictor is not significant. Only the two drug arms lie entirely to the right.
- The x-axis is on a **log scale**, so OR = 0.5 and OR = 2 are the same distance from 1.
{% endcapture %}
{% include question.html header="Forest plot with plot_oddsratio()" text=text %}

{% capture text %}
`run_logreg()` is built on base R's `glm()`. For base R, the outcome must be coded **0/1**, and you exponentiate the coefficients to get ORs:

```r
trial_glm <- trial |>
  mutate(controlled = if_else(controlled_week12 == "Yes", 1, 0))

fit <- glm(controlled ~ arm + age + sex + bmi + smoker,
           data = trial_glm, family = binomial)

round(exp(cbind(OR = coef(fit), confint.default(fit))), 3)
```

```r
                OR 2.5 %   97.5 %
(Intercept) 23.682 0.336 1671.098
armDrug A    8.376 2.772   25.307
armDrug B    4.894 1.687   14.197
age          0.959 0.914    1.006
sexMale      0.707 0.304    1.640
bmi          0.922 0.820    1.036
smokerYes    0.537 0.206    1.398
```

Identical ORs and CIs. pondeR adds VIFs, fit statistics, Firth's correction, and crude models for you.

💡 On the **[Statistical Analysis](../data%20analysis/statistical_analysis.html)** page of the previous section, logistic regression was used to **predict** (train/test split and accuracy). Here it is used to **explain** (odds ratios and CIs). Clinical research papers usually report the second.
{% endcapture %}
{% include question.html header="Check against base R: glm()" text=text %}

{% capture text %}
1. Which factors are associated with **dizziness**? Use `arm`, `age`, and `sex` as predictors.
2. Is **dry cough** associated with the arm? Look at the confidence interval for Drug A. Why is it so wide?
{% endcapture %}
{% capture solution %}
```r
# 1. Dizziness
run_logreg(trial, y = "dizziness", indep = c("arm", "age", "sex"), ref = "No") |>
  select(Predictor, OR, `95% CI lower`, `95% CI upper`, `p-value`, Significance)
```

```r
    Predictor          OR 95% CI lower 95% CI upper     p-value Significance
1 (Intercept)  0.03186828  0.001047601     0.969441 0.047954024            *
2   armDrug A  4.14862345  0.800768893    21.493188 0.090031083             
3   armDrug B 12.61191703  2.650780234    60.005145 0.001447918           **
4         age  1.01222977  0.958104018     1.069413 0.664628695             
5     sexMale  0.68978097  0.266161175     1.787630 0.444643332             
```

Only **Drug B** is significantly associated with dizziness (OR = 12.6, 95% CI 2.7 to 60.0, p = 0.001). This matches the chi-square post hoc result on **Categorical Associations**.

```r
# 2. Dry cough
run_logreg(trial, y = "dry_cough", indep = "arm", ref = "No") |>
  select(Predictor, OR, `95% CI lower`, `95% CI upper`, `p-value`)
```

```r
    Predictor          OR 95% CI lower 95% CI upper      p-value
1 (Intercept)  0.02564103   0.00352289    0.1866258 0.0002974448
2   armDrug A 13.00000000   1.57610497  107.2263604 0.0171921986
3   armDrug B  2.05263158   0.17861267   23.5890115 0.5637685763
```

Drug A has **13 times** the odds of dry cough (p = 0.017), but the 95% CI runs from **1.6 to 107**. Dry cough is **rare** (only 1 placebo patient had it), and estimates based on very few events are **imprecise**. A wide CI tells you to interpret the exact size of the OR with caution.
{% endcapture %}
{% include question.html header="Exercise: Predictors of side effects" text=text solution=solution %}

{% capture text %}
**Key Takeaways**

- Use **logistic regression** for a **binary** outcome: `run_logreg(data, y = , indep = , ref = )`.
- `crude = TRUE` gives **unadjusted** ORs; the default gives **adjusted** ORs.
- An OR whose **95% CI includes 1** is not significant.
- pondeR reports **VIFs**, **pseudo R²**, and applies **Firth's correction** automatically when needed.
- `plot_oddsratio()` draws a **forest plot**.
{% endcapture %}
{% include alert.html text=text color=secondary %}
